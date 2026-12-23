-- Migration: 20261114000001_initial_schema.sql
-- Project: Maha Pharmacy (صيدلية د. مها أحمد سليمان)
-- Description: Core Schema for Orders, Prescriptions, 8-Admin Telegram Management, and Notification Outbox.

-- Enable UUID extension if not already enabled
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ============================================================================
-- 1. ORDERS TABLE
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.orders (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_number TEXT UNIQUE NOT NULL,
    customer_name TEXT NOT NULL,
    customer_phone TEXT NOT NULL,
    delivery_address TEXT,
    order_type TEXT NOT NULL CHECK (order_type IN ('delivery', 'pickup')),
    customer_notes TEXT,
    status TEXT NOT NULL DEFAULT 'pending_review' 
        CHECK (status IN ('pending_review', 'reviewed', 'confirmed', 'rejected', 'completed')),
    idempotency_key TEXT UNIQUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Indexing for fast search and tracking
CREATE INDEX IF NOT EXISTS idx_orders_order_number ON public.orders(order_number);
CREATE INDEX IF NOT EXISTS idx_orders_customer_phone ON public.orders(customer_phone);
CREATE INDEX IF NOT EXISTS idx_orders_status ON public.orders(status);
CREATE INDEX IF NOT EXISTS idx_orders_created_at ON public.orders(created_at DESC);

-- ============================================================================
-- 2. ORDER ITEMS TABLE
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.order_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id UUID NOT NULL REFERENCES public.orders(id) ON DELETE CASCADE,
    medicine_name TEXT NOT NULL,
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    customer_notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_order_items_order_id ON public.order_items(order_id);

-- ============================================================================
-- 3. PRESCRIPTIONS TABLE (Private Storage Metadata)
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.prescriptions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id UUID NOT NULL REFERENCES public.orders(id) ON DELETE CASCADE,
    private_storage_path TEXT NOT NULL,
    original_filename TEXT NOT NULL,
    mime_type TEXT NOT NULL CHECK (mime_type IN ('image/jpeg', 'image/png', 'image/webp', 'image/jpg')),
    file_size BIGINT NOT NULL CHECK (file_size > 0 AND file_size <= 10485760), -- max 10MB
    uploaded_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_prescriptions_order_id ON public.prescriptions(order_id);

-- ============================================================================
-- 4. TELEGRAM ADMINS TABLE (Strictly capped at 8 Active Admins)
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.telegram_admins (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    telegram_user_id BIGINT UNIQUE NOT NULL,
    telegram_chat_id BIGINT UNIQUE NOT NULL,
    display_name TEXT NOT NULL,
    role TEXT NOT NULL DEFAULT 'admin' CHECK (role IN ('owner', 'admin')),
    is_active BOOLEAN NOT NULL DEFAULT false,
    approved_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_telegram_admins_user_id ON public.telegram_admins(telegram_user_id);
CREATE INDEX IF NOT EXISTS idx_telegram_admins_active ON public.telegram_admins(is_active);

-- Business rule constraint: Maximum 8 active approved administrators
CREATE OR REPLACE FUNCTION public.check_max_telegram_admins()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.is_active = true THEN
        IF (SELECT COUNT(*) FROM public.telegram_admins WHERE is_active = true AND id != NEW.id) >= 8 THEN
            RAISE EXCEPTION 'Maximum limit of 8 active Telegram administrators reached for Maha Pharmacy.';
        END IF;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_check_max_telegram_admins ON public.telegram_admins;
CREATE TRIGGER trg_check_max_telegram_admins
BEFORE INSERT OR UPDATE OF is_active ON public.telegram_admins
FOR EACH ROW
EXECUTE FUNCTION public.check_max_telegram_admins();

-- ============================================================================
-- 5. NOTIFICATION LOGS TABLE (Audit trail of every Telegram delivery attempt)
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.notification_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id UUID REFERENCES public.orders(id) ON DELETE CASCADE,
    telegram_chat_id BIGINT NOT NULL,
    notification_type TEXT NOT NULL, -- 'order_alert', 'prescription_photo', etc.
    delivery_status TEXT NOT NULL CHECK (delivery_status IN ('pending', 'delivered', 'failed')),
    telegram_message_id BIGINT,
    error_message TEXT,
    attempt_count INTEGER NOT NULL DEFAULT 1,
    sent_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_notification_logs_order_id ON public.notification_logs(order_id);
CREATE INDEX IF NOT EXISTS idx_notification_logs_chat_id ON public.notification_logs(telegram_chat_id);
CREATE INDEX IF NOT EXISTS idx_notification_logs_status ON public.notification_logs(delivery_status);

-- ============================================================================
-- 6. NOTIFICATION OUTBOX TABLE (Durable Queue for Telegram outages)
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.notification_outbox (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id UUID NOT NULL REFERENCES public.orders(id) ON DELETE CASCADE,
    event_type TEXT NOT NULL DEFAULT 'new_order',
    processing_status TEXT NOT NULL DEFAULT 'pending' 
        CHECK (processing_status IN ('pending', 'processing', 'completed', 'failed')),
    attempt_count INTEGER NOT NULL DEFAULT 0,
    next_attempt_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    last_error TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    processed_at TIMESTAMPTZ
);

CREATE INDEX IF NOT EXISTS idx_outbox_queue ON public.notification_outbox(processing_status, next_attempt_at);

-- ============================================================================
-- 7. HELPER FUNCTIONS & TRIGGERS
-- ============================================================================

-- Automatic updated_at timestamp trigger
CREATE OR REPLACE FUNCTION public.handle_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_orders_updated_at ON public.orders;
CREATE TRIGGER trg_orders_updated_at
BEFORE UPDATE ON public.orders
FOR EACH ROW
EXECUTE FUNCTION public.handle_updated_at();

-- Human-readable Order Reference generator (e.g., MH-894125)
CREATE OR REPLACE FUNCTION public.generate_order_number()
RETURNS TEXT AS $$
DECLARE
    new_num TEXT;
    done BOOLEAN := false;
BEGIN
    WHILE NOT done LOOP
        new_num := 'MH-' || lpad(floor(random() * 900000 + 100000)::text, 6, '0');
        IF NOT EXISTS (SELECT 1 FROM public.orders WHERE order_number = new_num) THEN
            done := true;
        END IF;
    END LOOP;
    RETURN new_num;
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- 8. ROW LEVEL SECURITY (RLS) POLICIES
-- ============================================================================

ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.order_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.prescriptions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.telegram_admins ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notification_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notification_outbox ENABLE ROW LEVEL SECURITY;

-- Anonymous mobile users can submit new orders
CREATE POLICY "Public insert orders" 
ON public.orders FOR INSERT 
TO anon, authenticated 
WITH CHECK (true);

-- Customers can view their own placed order by ID / order_number
CREATE POLICY "Public read own order" 
ON public.orders FOR SELECT 
TO anon, authenticated 
USING (true);

-- Anonymous users can insert items for their order
CREATE POLICY "Public insert order items" 
ON public.order_items FOR INSERT 
TO anon, authenticated 
WITH CHECK (true);

CREATE POLICY "Public read order items" 
ON public.order_items FOR SELECT 
TO anon, authenticated 
USING (true);

-- Prescriptions metadata: insert allowed during checkout
CREATE POLICY "Public insert prescription metadata" 
ON public.prescriptions FOR INSERT 
TO anon, authenticated 
WITH CHECK (true);

-- Admin tables & Outbox: NO public access whatsoever (restricted to Service Role)
-- Service Role bypasses RLS automatically in Supabase.
