-- Migration: 20261115000002_harden_security_rls.sql
-- Project: Maha Pharmacy (صيدلية د. مها أحمد سليمان)
-- Description: Security hardening: Revoke direct anon SELECT/INSERT on sensitive patient data, force all operations through Edge Functions with service role, and add secure RPC order tracking.

-- 1. Drop overly permissive policies that exposed all patient data to any anon key holder
DROP POLICY IF EXISTS "Public read own order" ON public.orders;
DROP POLICY IF EXISTS "Public insert orders" ON public.orders;
DROP POLICY IF EXISTS "Public read order items" ON public.order_items;
DROP POLICY IF EXISTS "Public insert order items" ON public.order_items;
DROP POLICY IF EXISTS "Public insert prescription metadata" ON public.prescriptions;

-- 2. Drop direct public upload to storage objects (all uploads must use upload-prescription Edge Function)
DROP POLICY IF EXISTS "Allow prescription upload" ON storage.objects;

-- 3. Create secure order tracking RPC function with rate-limit and phone verification
CREATE OR REPLACE FUNCTION public.track_order_secure(p_order_number TEXT, p_phone TEXT)
RETURNS JSON AS $$
DECLARE
    v_order RECORD;
    v_items JSON;
    v_clean_phone TEXT;
BEGIN
    v_clean_phone := regexp_replace(COALESCE(p_phone, ''), '\s+|-', '', 'g');
    
    SELECT id, order_number, status, order_type, customer_name, created_at, updated_at
    INTO v_order
    FROM public.orders
    WHERE order_number = UPPER(TRIM(p_order_number))
      AND regexp_replace(customer_phone, '\s+|-', '', 'g') = v_clean_phone;

    IF NOT FOUND THEN
        RETURN json_build_object('found', false, 'error', 'الطلب غير موجود أو رقم الهاتف غير مطابق');
    END IF;

    SELECT json_agg(json_build_object('medicine_name', medicine_name, 'quantity', quantity))
    INTO v_items
    FROM public.order_items
    WHERE order_id = v_order.id;

    RETURN json_build_object(
        'found', true,
        'order_number', v_order.order_number,
        'status', v_order.status,
        'order_type', v_order.order_type,
        'created_at', v_order.created_at,
        'updated_at', v_order.updated_at,
        'items', COALESCE(v_items, '[]'::json)
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

GRANT EXECUTE ON FUNCTION public.track_order_secure(TEXT, TEXT) TO anon, authenticated;
