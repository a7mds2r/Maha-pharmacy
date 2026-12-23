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
    const body = await req.json();
    const {
      customer_name,
      customer_phone,
      order_type, // 'delivery' or 'pickup' (or 'home')
      delivery_address,
      customer_notes,
      notes,
      items,
      idempotency_key,
    } = body;

    const finalNotes = (customer_notes || notes || "").toString().trim() || null;

    // 1. Validation
    if (!customer_name || typeof customer_name !== "string" || customer_name.trim().length < 2) {
      return new Response(
        JSON.stringify({ error: "يرجى إدخال اسم المريض بالكامل (حرفين على الأقل)" }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    const cleanPhone = (customer_phone || "").replace(/\s+/g, "").replace(/-/g, "");
    if (!cleanPhone || cleanPhone.length < 10) {
      return new Response(
        JSON.stringify({ error: "يرجى إدخال رقم هاتف صحيح للتواصل (11 رقم)" }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    const normalizedOrderType = order_type === "home" || order_type === "delivery" ? "delivery" : "pickup";

    if (normalizedOrderType === "delivery" && (!delivery_address || delivery_address.trim().length < 3)) {
      return new Response(
        JSON.stringify({ error: "يرجى إدخال عنوان التوصيل بالتفصيل" }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // 2. Check Idempotency (prevent duplicate orders)
    if (idempotency_key) {
      const { data: existingOrder } = await supabase
        .from("orders")
        .select("id, order_number, status, created_at")
        .eq("idempotency_key", idempotency_key)
        .maybeSingle();

      if (existingOrder) {
        return new Response(
          JSON.stringify({
            success: true,
            is_duplicate: true,
            order: existingOrder,
          }),
          { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } }
        );
      }
    }

    // 3. Generate Unique Order Number (e.g., MH-XXXXXX)
    const { data: numData } = await supabase.rpc("generate_order_number");
    const orderNumber = numData || `MH-${Math.floor(100000 + Math.random() * 900000)}`;

    // 4. Insert Order
    const { data: order, error: orderErr } = await supabase
      .from("orders")
      .insert({
        order_number: orderNumber,
        customer_name: customer_name.trim(),
        customer_phone: cleanPhone,
        delivery_address: normalizedOrderType === "delivery" ? delivery_address.trim() : null,
        order_type: normalizedOrderType,
        customer_notes: finalNotes,
        status: "pending_review",
        idempotency_key: idempotency_key || null,
      })
      .select()
      .single();

    if (orderErr) {
      console.error("Order insertion error:", orderErr);
      throw orderErr;
    }

    // 5. Insert Items (if any)
    if (items && Array.isArray(items) && items.length > 0) {
      const orderItems = items.map((item: any) => ({
        order_id: order.id,
        medicine_name: item.medicine_name || item.name || "صنف دوائي",
        quantity: Math.max(1, parseInt(item.quantity || 1, 10)),
        customer_notes: item.notes || null,
      }));

      const { error: itemsErr } = await supabase.from("order_items").insert(orderItems);
      if (itemsErr) {
        console.error("Order items insertion error:", itemsErr);
      }
    }

    // 6. Insert Outbox Event for reliable notification
    await supabase.from("notification_outbox").insert({
      order_id: order.id,
      event_type: "new_order",
      processing_status: "pending",
    });

    // 7. Trigger notify-admins in background (only when NO image/prescription is pending upload)
    const hasImagePending = body.has_prescription === true || body.has_image === true;
    if (!hasImagePending) {
      EdgeRuntime.waitUntil(
        fetch(`${supabaseUrl}/functions/v1/notify-admins`, {
          method: "POST",
          headers: {
            "Content-Type": "application/json",
            Authorization: `Bearer ${supabaseServiceRoleKey}`,
          },
          body: JSON.stringify({ order_id: order.id }),
        }).catch((err) => console.error("Async notification error:", err))
      );
    }

    return new Response(
      JSON.stringify({
        success: true,
        order: {
          id: order.id,
          order_number: order.order_number,
          status: order.status,
          created_at: order.created_at,
        },
      }),
      { status: 201, headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  } catch (err: any) {
    console.error("Create order failed:", err);
    return new Response(
      JSON.stringify({ error: err.message || "فشل في حفظ الطلب، يرجى المحاولة مرة أخرى" }),
      { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  }
});
