import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "npm:@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "X-Content-Type-Options": "nosniff",
  "X-Frame-Options": "DENY",
  "Referrer-Policy": "strict-origin-when-cross-origin",
};

// Identify the file from its own bytes. The declared content type and the
// filename come from the client and prove nothing, so the extension and the
// stored mime type are decided here. The prescriptions bucket accepts JPEG,
// PNG, WebP and PDF; these are the only four we store.
//
// Order matters: the three image checks stay exactly as they were and run
// first, so nothing that classified as an image can change class by adding
// the PDF branch after them.
function sniffFileType(
  bytes: Uint8Array,
): { mimeType: string; extension: string } | null {
  if (bytes.length >= 3 && bytes[0] === 0xff && bytes[1] === 0xd8 && bytes[2] === 0xff) {
    return { mimeType: "image/jpeg", extension: "jpg" };
  }
  if (
    bytes.length >= 8 &&
    bytes[0] === 0x89 && bytes[1] === 0x50 && bytes[2] === 0x4e && bytes[3] === 0x47 &&
    bytes[4] === 0x0d && bytes[5] === 0x0a && bytes[6] === 0x1a && bytes[7] === 0x0a
  ) {
    return { mimeType: "image/png", extension: "png" };
  }
  if (
    bytes.length >= 12 &&
    bytes[0] === 0x52 && bytes[1] === 0x49 && bytes[2] === 0x46 && bytes[3] === 0x46 &&
    bytes[8] === 0x57 && bytes[9] === 0x45 && bytes[10] === 0x42 && bytes[11] === 0x50
  ) {
    return { mimeType: "image/webp", extension: "webp" };
  }
  // "%PDF-" at byte 0. The extension on the file is irrelevant; only this is
  // trusted. Whether the document is complete or password protected is
  // checked in the app before upload, where the customer can be told why.
  if (
    bytes.length >= 5 &&
    bytes[0] === 0x25 && bytes[1] === 0x50 && bytes[2] === 0x44 &&
    bytes[3] === 0x46 && bytes[4] === 0x2d
  ) {
    return { mimeType: "application/pdf", extension: "pdf" };
  }
  return null;
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  if (req.method !== "POST") {
    return new Response(JSON.stringify({ error: "Method not allowed" }), {
      status: 405,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }

  const supabaseUrl = Deno.env.get("SUPABASE_URL");
  const supabaseServiceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");

  if (!supabaseUrl || !supabaseServiceRoleKey) {
    return new Response(JSON.stringify({ error: "Server configuration missing" }), {
      status: 500,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }

  const supabase = createClient(supabaseUrl, supabaseServiceRoleKey);

  try {
    const formData = await req.formData();
    const orderId = formData.get("order_id") as string;
    const file = formData.get("file") as File;

    if (!orderId) {
      return new Response(JSON.stringify({ error: "order_id is required" }), {
        status: 400,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    if (!file || !(file instanceof File)) {
      return new Response(JSON.stringify({ error: "Prescription/Medicine image file is required" }), {
        status: 400,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    // 1. Verify Order Exists
    const { data: order, error: orderCheckErr } = await supabase
      .from("orders")
      .select("id, order_number")
      .eq("id", orderId)
      .maybeSingle();

    if (orderCheckErr || !order) {
      return new Response(JSON.stringify({ error: "Order not found" }), {
        status: 404,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    // 2. Validate File Size (Max 25MB)
    const MAX_SIZE = 25 * 1024 * 1024; // 25MB
    if (file.size > MAX_SIZE) {
      return new Response(
        JSON.stringify({ error: "حجم الصورة يتجاوز الحد الأقصى المسموح به (25 ميجابايت)" }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // 3. Read the bytes once and identify the image from them.
    const fileBytes = await file.arrayBuffer();
    const detected = sniffFileType(new Uint8Array(fileBytes));

    if (!detected) {
      return new Response(
        JSON.stringify({
          error:
            "الملف مش صورة أو PDF مدعوم. ارفع صورة JPG أو PNG أو WebP أو ملف PDF.",
        }),
        { status: 415, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    const extension = detected.extension;
    const contentType = detected.mimeType;

    // 4. Generate Unique Non-guessable Storage Path
    const storagePath = `${orderId}/rx_${Date.now()}_${crypto.randomUUID().slice(0, 8)}.${extension}`;

    // 5. Upload to Private 'prescriptions' Bucket
    const { error: uploadErr } = await supabase.storage
      .from("prescriptions")
      .upload(storagePath, fileBytes, {
        contentType: contentType,
        upsert: true,
      });

    if (uploadErr) {
      console.error("Storage upload error:", uploadErr);
      throw uploadErr;
    }

    // 6. Record metadata in 'prescriptions' table
    const { data: rxRecord, error: dbErr } = await supabase
      .from("prescriptions")
      .insert({
        order_id: orderId,
        private_storage_path: storagePath,
        original_filename: file.name || `prescription.${extension}`,
        mime_type: contentType,
        file_size: file.size,
      })
      .select()
      .single();

    if (dbErr) {
      console.error("Prescription DB record error:", dbErr);
      throw dbErr;
    }

    // 7. Notification will be triggered once all images in the order finish uploading
    return new Response(
      JSON.stringify({
        success: true,
        prescription: {
          id: rxRecord.id,
          order_id: rxRecord.order_id,
          storage_path: rxRecord.private_storage_path,
          file_size: rxRecord.file_size,
          uploaded_at: rxRecord.uploaded_at,
        },
      }),
      { status: 201, headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  } catch (err: any) {
    console.error("Upload prescription failed:", err);
    return new Response(
      JSON.stringify({ error: err.message || "فشل في رفع صورة الروشتة أو علبة الدواء" }),
      { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  }
});
