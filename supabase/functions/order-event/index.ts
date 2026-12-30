import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "npm:@supabase/supabase-js@2";

// Public, but narrow: the app asks for an order event by order number + phone.
// The server checks that pair against the database and then calls notify-admins
// with the service role. The caller never supplies the message content.

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "X-Content-Type-Options": "nosniff",
  "X-Frame-Options": "DENY",
  "Referrer-Policy": "strict-origin-when-cross-origin",
};

const ALLOWED_EVENTS = ["new_order", "delivered"];

function normalizePhone(raw: unknown): string {
  const digits = String(raw ?? "").replace(/[^0-9]/g, "");
  if (digits.startsWith("0020")) return "0" + digits.substring(4);
  if (digits.startsWith("20") && digits.length === 12) {
    return "0" + digits.substring(2);
  }
  if (digits.length === 10 && !digits.startsWith("0")) return "0" + digits;
  return digits;
}

function json(body: unknown, status: number) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  if (req.method !== "POST") {
    return json({ error: "Method not allowed" }, 405);
  }

  const supabaseUrl = Deno.env.get("SUPABASE_URL");
  const supabaseServiceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");

  if (!supabaseUrl || !supabaseServiceRoleKey) {
    return json({ error: "Server configuration missing" }, 500);
  }

  const supabase = createClient(supabaseUrl, supabaseServiceRoleKey);

  try {
    const body = await req.json();
    const orderNumber = String(body.order_number ?? "").trim().toUpperCase();
    const phone = normalizePhone(body.phone);
    const eventType = String(body.event_type ?? "new_order");

    if (
      !orderNumber || phone.length < 10 || !ALLOWED_EVENTS.includes(eventType)
    ) {
      return json({
        error: "order_number, phone and a valid event_type are required",
      }, 400);
    }

    const { data: order } = await supabase
      .from("orders")
      .select("id, order_number, customer_phone")
      .eq("order_number", orderNumber)
      .maybeSingle();

    if (!order) {
      return json({ error: "Order not found" }, 404);
    }

    if (normalizePhone(order.customer_phone) !== phone) {
      return json({ error: "Phone number does not match this order" }, 403);
    }

    const notifyRes = await fetch(`${supabaseUrl}/functions/v1/notify-admins`, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        Authorization: `Bearer ${supabaseServiceRoleKey}`,
      },
      body: JSON.stringify({ order_id: order.id, event_type: eventType }),
    });

    const notifyJson = await notifyRes.json().catch(() => ({}));

    if (!notifyRes.ok || notifyJson.success !== true) {
      console.error(
        "order-event: notify-admins failed",
        notifyRes.status,
        notifyJson,
      );
      return json(
        { success: false, error: "Notification could not be sent" },
        502,
      );
    }

    return json({ success: true }, 200);
  } catch (err: any) {
    console.error("order-event failed:", err);
    return json(
      { success: false, error: "Request could not be processed" },
      500,
    );
  }
});
