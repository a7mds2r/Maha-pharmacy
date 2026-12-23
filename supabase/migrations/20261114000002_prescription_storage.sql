-- Migration: 20261114000002_prescription_storage.sql
-- Project: Maha Pharmacy (صيدلية د. مها أحمد سليمان)
-- Description: Private Prescription Storage Bucket & Zero-Trust RLS Policies.

-- ============================================================================
-- 1. CREATE PRIVATE BUCKET: prescriptions
-- ============================================================================
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
    'prescriptions',
    'prescriptions',
    false, -- STRICTLY PRIVATE: No direct public internet access
    10485760, -- 10MB file size limit in bytes (10 * 1024 * 1024)
    ARRAY['image/jpeg', 'image/png', 'image/webp', 'image/jpg']
)
ON CONFLICT (id) DO UPDATE SET
    public = false,
    file_size_limit = 10485760,
    allowed_mime_types = ARRAY['image/jpeg', 'image/png', 'image/webp', 'image/jpg'];

-- ============================================================================
-- 2. STORAGE RLS POLICIES FOR storage.objects
-- ============================================================================

-- Allow anonymous or authenticated app users to securely upload prescription files
-- Only into the 'prescriptions' bucket
DO $$ BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_policies 
        WHERE schemaname = 'storage' AND tablename = 'objects' AND policyname = 'Allow prescription upload'
    ) THEN
        CREATE POLICY "Allow prescription upload"
        ON storage.objects FOR INSERT
        TO anon, authenticated
        WITH CHECK (
            bucket_id = 'prescriptions'
        );
    END IF;
END $$;

-- Privacy Note:
-- NO PUBLIC SELECT POLICY is granted on 'prescriptions' objects.
-- Anonymous users cannot list, search, or browse other people's prescriptions.
-- Only the Service Role (used by our Edge Functions) or time-limited Signed URLs can retrieve the image.
