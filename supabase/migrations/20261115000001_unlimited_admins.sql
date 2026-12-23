-- Migration: Allow Unlimited Telegram Admins
-- Author: Maha Pharmacy System
-- Date: 2026-11-15

CREATE OR REPLACE FUNCTION check_max_telegram_admins()
RETURNS TRIGGER AS $$
BEGIN
  -- Unlimited admins allowed
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;
