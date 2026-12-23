import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "npm:@supabase/supabase-js@2";

Deno.serve(async (req: Request) => {
  const supabaseUrl = Deno.env.get("SUPABASE_URL");
  const supabaseServiceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");

  if (!supabaseUrl || !supabaseServiceRoleKey) {
    return new Response(JSON.stringify({ error: "Server configuration missing" }), {
      status: 500,
      headers: { "Content-Type": "application/json" },
    });
  }

  // Secure queue endpoint: Require Service Role Key or Cron Secret
  const authHeader = req.headers.get("authorization");
  const cronSecret = Deno.env.get("CRON_SECRET");
  const isAuthorized =
    authHeader === `Bearer ${supabaseServiceRoleKey}` ||
    (cronSecret && (authHeader === `Bearer ${cronSecret}` || req.headers.get("x-cron-secret") === cronSecret));

  if (!isAuthorized) {
    return new Response(JSON.stringify({ error: "Unauthorized access to queue worker" }), {
      status: 401,
      headers: { "Content-Type": "application/json" },
    });
  }

  const supabase = createClient(supabaseUrl, supabaseServiceRoleKey);

  try {
    const now = new Date().toISOString();

    // 1. Fetch pending or retryable outbox items
    const { data: queueItems, error: fetchErr } = await supabase
      .from("notification_outbox")
      .select("id, order_id, attempt_count")
      .in("processing_status", ["pending", "failed"])
      .lte("next_attempt_at", now)
      .lt("attempt_count", 5)
      .order("created_at", { ascending: true })
      .limit(10);

    if (fetchErr) throw fetchErr;

    if (!queueItems || queueItems.length === 0) {
      return new Response(
        JSON.stringify({ success: true, message: "Queue is empty, no pending notifications" }),
        { status: 200, headers: { "Content-Type": "application/json" } }
      );
    }

    const processed = [];

    for (const item of queueItems) {
      // Mark as processing
      await supabase
        .from("notification_outbox")
        .update({ processing_status: "processing" })
        .eq("id", item.id);

      try {
        // Invoke notify-admins
        const notifyRes = await fetch(`${supabaseUrl}/functions/v1/notify-admins`, {
          method: "POST",
          headers: {
            "Content-Type": "application/json",
            Authorization: `Bearer ${supabaseServiceRoleKey}`,
          },
          body: JSON.stringify({ order_id: item.order_id }),
        });

        const notifyJson = await notifyRes.json();

        if (notifyJson.success) {
          await supabase
            .from("notification_outbox")
            .update({
              processing_status: "completed",
              processed_at: new Date().toISOString(),
              attempt_count: item.attempt_count + 1,
            })
            .eq("id", item.id);

          processed.push({ id: item.id, order_id: item.order_id, status: "completed" });
        } else {
          throw new Error(notifyJson.message || "Failed to notify");
        }
      } catch (err: any) {
        const nextAttempt = new Date(Date.now() + Math.pow(2, item.attempt_count) * 60 * 1000).toISOString();
        const finalStatus = item.attempt_count + 1 >= 5 ? "failed" : "pending";

        await supabase
          .from("notification_outbox")
          .update({
            processing_status: finalStatus,
            attempt_count: item.attempt_count + 1,
            next_attempt_at: nextAttempt,
            last_error: err.message,
          })
          .eq("id", item.id);

        processed.push({ id: item.id, order_id: item.order_id, status: "retried", error: err.message });
      }
    }

    return new Response(
      JSON.stringify({ success: true, processed_count: processed.length, items: processed }),
      { status: 200, headers: { "Content-Type": "application/json" } }
    );
  } catch (err: any) {
    console.error("Queue worker error:", err);
    return new Response(JSON.stringify({ error: err.message }), {
      status: 500,
      headers: { "Content-Type": "application/json" },
    });
  }
});
