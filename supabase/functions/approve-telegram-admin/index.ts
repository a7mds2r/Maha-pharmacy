import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "npm:@supabase/supabase-js@2";

const TELEGRAM_API_URL = "https://api.telegram.org/bot";

Deno.serve(async (req: Request) => {
  if (req.method !== "POST") {
    return new Response(JSON.stringify({ error: "Method not allowed" }), {
      status: 405,
      headers: { "Content-Type": "application/json" },
    });
  }

  const supabaseUrl = Deno.env.get("SUPABASE_URL");
  const supabaseServiceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  const botToken = Deno.env.get("TELEGRAM_BOT_TOKEN");
  const ownerSecret = Deno.env.get("OWNER_BOOTSTRAP_TOKEN");

  // Validate owner authorization header
  const authHeader = req.headers.get("x-owner-token") || req.headers.get("authorization");
  if (!ownerSecret || (authHeader !== `Bearer ${ownerSecret}` && authHeader !== ownerSecret)) {
    return new Response(
      JSON.stringify({ error: "Unauthorized: Invalid or missing owner credentials" }),
      {
        status: 401,
        headers: { "Content-Type": "application/json" },
      }
    );
  }

  if (!supabaseUrl || !supabaseServiceRoleKey) {
    return new Response(JSON.stringify({ error: "Server configuration missing" }), {
      status: 500,
      headers: { "Content-Type": "application/json" },
    });
  }

  const supabase = createClient(supabaseUrl, supabaseServiceRoleKey);

  try {
    const { telegram_user_id, action } = await req.json();

    if (!telegram_user_id) {
      return new Response(JSON.stringify({ error: "telegram_user_id is required" }), {
        status: 400,
        headers: { "Content-Type": "application/json" },
      });
    }

    // Fetch the target admin record
    const { data: admin, error: fetchErr } = await supabase
      .from("telegram_admins")
      .select("*")
      .eq("telegram_user_id", telegram_user_id)
      .maybeSingle();

    if (fetchErr || !admin) {
      return new Response(JSON.stringify({ error: "Admin record not found" }), {
        status: 404,
        headers: { "Content-Type": "application/json" },
      });
    }

    if (action === "reject" || action === "deactivate") {
      // Deactivate admin
      const { error: updateErr } = await supabase
        .from("telegram_admins")
        .update({ is_active: false })
        .eq("telegram_user_id", telegram_user_id);

      if (updateErr) throw updateErr;

      if (botToken) {
        await fetch(`${TELEGRAM_API_URL}${botToken}/sendMessage`, {
          method: "POST",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify({
            chat_id: admin.telegram_chat_id,
            text: "⚠️ تم إلغاء تفعيل حسابك من قبل مالك صيدلية د. مها.",
          }),
        });
      }

      return new Response(
        JSON.stringify({ success: true, message: `Admin ${telegram_user_id} deactivated` }),
        { status: 200, headers: { "Content-Type": "application/json" } }
      );
    }

    // Default action: APPROVE (Unlimited admins allowed)
    // Activate the admin
    const { error: approveErr } = await supabase
      .from("telegram_admins")
      .update({
        is_active: true,
        approved_at: new Date().toISOString(),
      })
      .eq("telegram_user_id", telegram_user_id);

    if (approveErr) throw approveErr;

    // Send Telegram Notification to the approved Admin
    if (botToken) {
      await fetch(`${TELEGRAM_API_URL}${botToken}/sendMessage`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          chat_id: admin.telegram_chat_id,
          text: `🎉 <b>تهانينا يا دكتور!</b>\nتم اعتماد وتفعيل حسابك رسمياً كمسؤول في <b>صيدلية د. مها أحمد سليمان</b>.\n\nستصلك الآن كافة إشعارات الطلبات الجديدة وتفاصيل الروشتات الطبية أولاً بأول.`,
          parse_mode: "HTML",
        }),
      });
    }

    // Fetch all current active admins for reporting
    const { data: activeAdmins } = await supabase
      .from("telegram_admins")
      .select("telegram_user_id, display_name, role, is_active, approved_at")
      .eq("is_active", true);

    return new Response(
      JSON.stringify({
        success: true,
        message: `Admin ${admin.display_name} approved successfully.`,
        active_count: activeAdmins?.length || 0,
        max_allowed: "unlimited",
        active_admins: activeAdmins,
      }),
      { status: 200, headers: { "Content-Type": "application/json" } }
    );
  } catch (err: any) {
    console.error("Approve admin error:", err);
    return new Response(JSON.stringify({ error: err.message }), {
      status: 500,
      headers: { "Content-Type": "application/json" },
    });
  }
});
