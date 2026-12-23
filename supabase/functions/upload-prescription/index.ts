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

    // 3. Robust Universal Image Format Handling (Accept ANY image: JPG, PNG, WEBP, HEIC, HEIF, GIF, BMP, etc.)
    const rawMime = (file.type || "").toLowerCase().trim();
    const origFilename = (file.name || "prescription.jpg").toLowerCase().trim();

    let extension = "jpg";
    let contentType = "image/jpeg";

    if (rawMime.includes("png") || origFilename.endsWith(".png")) {
      extension = "png";
      contentType = "image/png";
    } else if (rawMime.includes("webp") || origFilename.endsWith(".webp")) {
      extension = "webp";
      contentType = "image/webp";
    } else if (rawMime.includes("heic") || origFilename.endsWith(".heic")) {
      extension = "heic";
      contentType = "image/heic";
    } else if (rawMime.includes("heif") || origFilename.endsWith(".heif")) {
      extension = "heif";
      contentType = "image/heif";
    } else if (rawMime.includes("gif") || origFilename.endsWith(".gif")) {
      extension = "gif";
      contentType = "image/gif";
    } else if (rawMime.includes("bmp") || origFilename.endsWith(".bmp")) {
      extension = "bmp";
      contentType = "image/bmp";
    } else {
      extension = "jpg";
      contentType = "image/jpeg";
    }

    // 4. Generate Unique Non-guessable Storage Path
    const storagePath = `${orderId}/rx_${Date.now()}_${crypto.randomUUID().slice(0, 8)}.${extension}`;

    // 5. Upload to Private 'prescriptions' Bucket
    const fileBytes = await file.arrayBuffer();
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
