import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "npm:@supabase/supabase-js@2";

const TELEGRAM_API_URL = "https://api.telegram.org/bot";

// Names come from Telegram profiles, so they can contain &, < or >. Injected
// raw into an HTML message, one of those makes Telegram reject the whole
// message with "can't parse entities" and the person gets nothing at all.
function escapeHtml(value: string | null | undefined): string {
  if (!value) return "";
  return String(value)
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .replace(/"/g, "&quot;")
    .replace(/'/g, "&#39;");
}

// Sent when someone sends the bot something that is not a command: a photo,
// voice note, sticker, document, location or contact. The bot only runs
// commands, so say that and list them instead of staying silent.
const NON_TEXT_REPLY =
  `📎 <b>البوت بيستقبل أوامر مكتوبة بس.</b>\n` +
  `────────────────────\n` +
  `• <code>/test</code> — فحص اتصال البوت والإشعارات\n` +
  `• <code>/help</code> — دليل الأوامر\n` +
  `• <code>/start</code> — تسجيل الحساب أو عرض حالته\n` +
  `• <code>/admins</code> — قائمة المسؤولين المعتمدين\n` +
  `• <code>/approve</code> و <code>/deactivate</code> — إدارة المسؤولين (للمالك)\n` +
  `────────────────────\n` +
  `📷 <i>صور الروشتات بترفع من التطبيق نفسه، مش من هنا.</i>`;

Deno.serve(async (req: Request) => {
  // Only accept POST requests from Telegram
  if (req.method !== "POST") {
    return new Response(JSON.stringify({ error: "Method not allowed" }), {
      status: 405,
      headers: { "Content-Type": "application/json" },
    });
  }

  // 1. Verify Secret Webhook Token from Telegram Header
  const secretHeader = req.headers.get("x-telegram-bot-api-secret-token");
  const configuredSecret = Deno.env.get("TELEGRAM_WEBHOOK_SECRET");

  if (!configuredSecret) {
    console.error(
      "TELEGRAM_WEBHOOK_SECRET is not set: refusing every update. Set the secret and re-register the webhook with the same secret_token.",
    );
    return new Response(JSON.stringify({ error: "Webhook secret is not configured" }), {
      status: 503,
      headers: { "Content-Type": "application/json" },
    });
  }

  if (secretHeader !== configuredSecret) {
    console.warn("Unauthorized webhook call rejected: Secret token mismatch");
    return new Response(JSON.stringify({ error: "Unauthorized" }), {
      status: 401,
      headers: { "Content-Type": "application/json" },
    });
  }

  const botToken = Deno.env.get("TELEGRAM_BOT_TOKEN");
  const supabaseUrl = Deno.env.get("SUPABASE_URL");
  const supabaseServiceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  const configuredBootstrapToken = Deno.env.get("OWNER_BOOTSTRAP_TOKEN");

  // Accept configured token from environment variable only (no hardcoded credentials)
  const validOwnerTokens = [
    configuredBootstrapToken,
  ].filter(Boolean);

  if (!botToken || !supabaseUrl || !supabaseServiceRoleKey) {
    console.error("Missing critical environment variables");
    return new Response(JSON.stringify({ error: "Configuration error" }), {
      status: 500,
      headers: { "Content-Type": "application/json" },
    });
  }

  const supabase = createClient(supabaseUrl, supabaseServiceRoleKey);

  // Helper 1: Send Telegram Text Message
  const sendTelegramMessage = async (
    chatId: number | string,
    text: string,
    replyMarkup?: any
  ) => {
    try {
      const payload: any = {
        chat_id: chatId,
        text: text,
        parse_mode: "HTML",
      };
      if (replyMarkup) {
        payload.reply_markup = replyMarkup;
      }
      const res = await fetch(`${TELEGRAM_API_URL}${botToken}/sendMessage`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(payload),
      });
      if (!res.ok) {
        console.error(
          "sendMessage rejected by Telegram:",
          res.status,
          (await res.text()).slice(0, 300),
        );
      }
    } catch (err) {
      console.error("Failed to send message to Telegram:", err);
    }
  };

  // Helper 2: Answer Callback Query (popup on user's phone)
  const answerCallbackQuery = async (
    callbackQueryId: string,
    text?: string,
    showAlert: boolean = false
  ) => {
    try {
      await fetch(`${TELEGRAM_API_URL}${botToken}/answerCallbackQuery`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          callback_query_id: callbackQueryId,
          text: text,
          show_alert: showAlert,
        }),
      });
    } catch (err) {
      console.error("Failed to answer callback query:", err);
    }
  };

  // Helper 3: Edit Message Text
  const editMessageText = async (
    chatId: number | string,
    messageId: number,
    text: string,
    replyMarkup?: any
  ) => {
    try {
      const payload: any = {
        chat_id: chatId,
        message_id: messageId,
        text: text,
        parse_mode: "HTML",
      };
      if (replyMarkup) {
        payload.reply_markup = replyMarkup;
      }
      await fetch(`${TELEGRAM_API_URL}${botToken}/editMessageText`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(payload),
      });
    } catch (err) {
      console.error("Failed to edit message text:", err);
    }
  };

  try {
    const update = await req.json();

    // =========================================================================
    // A. HANDLE INLINE BUTTON CLICKS (CALLBACK QUERIES)
    // =========================================================================
    if (update.callback_query) {
      const cb = update.callback_query;
      const callerUserId = cb.from?.id;
      const data: string = cb.data || "";

      // Verify Caller is an active OWNER
      const { data: callerAdmin } = await supabase
        .from("telegram_admins")
        .select("role, is_active")
        .eq("telegram_user_id", callerUserId)
        .maybeSingle();

      if (!callerAdmin || callerAdmin.role !== "owner" || !callerAdmin.is_active) {
        await answerCallbackQuery(
          cb.id,
          "❌ عذراً، اعتماد وتفعيل المسؤولين مخصص لمالك الصيدلية فقط.",
          true
        );
        return new Response(JSON.stringify({ ok: true }), { status: 200 });
      }

      // Action 1: APPROVE ADMIN
      if (data.startsWith("approve:")) {
        const targetUserId = parseInt(data.replace("approve:", ""), 10);

        const { data: updatedAdmin, error: updateErr } = await supabase
          .from("telegram_admins")
          .update({
            is_active: true,
            approved_at: new Date().toISOString(),
          })
          .eq("telegram_user_id", targetUserId)
          .select("telegram_chat_id, display_name")
          .maybeSingle();

        if (updateErr || !updatedAdmin) {
          await answerCallbackQuery(cb.id, "❌ تعذر تفعيل الحساب أو لم يتم العثور عليه.", true);
        } else {
          await answerCallbackQuery(cb.id, "✅ تم تفعيل حساب المسؤول بنجاح!");

          // Edit Owner's message
          if (cb.message?.chat?.id && cb.message?.message_id) {
            await editMessageText(
              cb.message.chat.id,
              cb.message.message_id,
              `✅ <b>تم اعتماد المسؤول وتفعيله بنجاح!</b>\n• الاسم: <b>${updatedAdmin.display_name}</b>\n• المعرف: <code>${targetUserId}</code>\n• الحالة: نشط لاستلام كافة الإشعارات ♾️`
            );
          }

          // Notify the new admin
          if (updatedAdmin.telegram_chat_id) {
            await sendTelegramMessage(
              updatedAdmin.telegram_chat_id,
              `🎉 <b>مبروك! تم اعتماد حسابك بنجاح!</b>\n` +
              `تمت موافقة مالك صيدلية د. مها أحمد سليمان على طلب انضمامك.\n` +
              `ستصلك الآن إشعارات كافة الطلبات والروشتات الجديدة مع مواقع خرائط Google فوراً 🚀.`
            );
          }
        }
        return new Response(JSON.stringify({ ok: true }), { status: 200 });
      }

      // Action 2: REJECT ADMIN
      if (data.startsWith("reject:")) {
        const targetUserId = parseInt(data.replace("reject:", ""), 10);

        // The reject button is only ever offered for a pending applicant, but
        // the callback data comes from the client, so refuse to switch off an
        // active owner through it.
        const { data: rejectTarget } = await supabase
          .from("telegram_admins")
          .select("role, is_active")
          .eq("telegram_user_id", targetUserId)
          .maybeSingle();

        if (rejectTarget?.role === "owner" && rejectTarget.is_active) {
          await answerCallbackQuery(
            cb.id,
            "❌ حساب مالك مفعّل، مش بيترفض من هنا.",
            true
          );
          return new Response(JSON.stringify({ ok: true }), { status: 200 });
        }

        const { data: updatedAdmin } = await supabase
          .from("telegram_admins")
          .update({ is_active: false })
          .eq("telegram_user_id", targetUserId)
          .select("display_name")
          .maybeSingle();

        await answerCallbackQuery(cb.id, "❌ تم رفض طلب الانضمام.");

        if (cb.message?.chat?.id && cb.message?.message_id) {
          await editMessageText(
            cb.message.chat.id,
            cb.message.message_id,
            `❌ <b>تم رفض طلب انضمام:</b>\n• الاسم: <b>${updatedAdmin?.display_name || targetUserId}</b>\n• المعرف: <code>${targetUserId}</code>\n• الحالة: غير مفعّل.`
          );
        }
        return new Response(JSON.stringify({ ok: true }), { status: 200 });
      }

      // A button this webhook does not handle: still answer it, otherwise the
      // tap spins on the person's phone until it times out.
      await answerCallbackQuery(cb.id, "الزرار ده مش متاح دلوقتي.");
      return new Response(JSON.stringify({ ok: true }), { status: 200 });
    }

    // =========================================================================
    // B. HANDLE TEXT MESSAGES & COMMANDS
    // =========================================================================
    const message = update.message;
    if (!message) {
      return new Response(JSON.stringify({ ok: true, note: "Non-message update" }), {
        status: 200,
        headers: { "Content-Type": "application/json" },
      });
    }

    // A message with no text: a photo, voice note, sticker, document, location
    // or contact. Answer it instead of staying silent. This must never throw:
    // a failed reply is logged and the webhook still returns 200 so Telegram
    // does not retry the same update forever.
    if (!message.text) {
      const nonTextChatId = message.chat?.id;
      if (nonTextChatId) {
        try {
          const res = await fetch(`${TELEGRAM_API_URL}${botToken}/sendMessage`, {
            method: "POST",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify({
              chat_id: nonTextChatId,
              text: NON_TEXT_REPLY,
              parse_mode: "HTML",
            }),
          });
          if (!res.ok) {
            console.error(
              "Non-text reply rejected by Telegram:",
              res.status,
              (await res.text()).slice(0, 300),
            );
          }
        } catch (err) {
          console.error("Failed to send non-text reply:", err);
        }
      }
      return new Response(JSON.stringify({ ok: true, note: "Non-text update" }), {
        status: 200,
        headers: { "Content-Type": "application/json" },
      });
    }

    const chatId = message.chat.id;
    const userId = message.from?.id;
    const displayName = [
      message.from?.first_name,
      message.from?.last_name,
      message.from?.username ? `(@${message.from.username})` : "",
    ]
      .filter(Boolean)
      .join(" ") || `User ${userId}`;
    const displayNameHtml = escapeHtml(displayName);

    const text = message.text.trim();

    // -------------------------------------------------------------------------
    // 1. MAKE THIS PHONE OWNER: /bootstrap <token> OR /setowner <token> OR /admin <token>
    // -------------------------------------------------------------------------
    if (
      text.startsWith("/bootstrap") ||
      text.startsWith("/setowner") ||
      text.startsWith("/claimowner") ||
      text.startsWith("/admin") ||
      text.startsWith("/owner")
    ) {
      const parts = text.split(" ");
      const providedToken = parts[1];

      // Check if token matches valid secrets
      const isTokenValid = providedToken && validOwnerTokens.includes(providedToken);

      if (!isTokenValid) {
        await sendTelegramMessage(
          chatId,
          "❌ <b>رمز المصادقة غير صحيح!</b>\nيرجى التأكد من إدخال رمز الأمان المعتمد (مثال: <code>/bootstrap &lt;الرمز&gt;</code>)."
        );
        return new Response(JSON.stringify({ ok: true }), { status: 200 });
      }

      // Upsert caller as Owner & Active (Allows multiple owners / unlimited devices)
      const { error } = await supabase.from("telegram_admins").upsert(
        {
          telegram_user_id: userId,
          telegram_chat_id: chatId,
          display_name: displayName,
          role: "owner",
          is_active: true,
          approved_at: new Date().toISOString(),
        },
        { onConflict: "telegram_user_id" }
      );

      if (error) {
        console.error("Bootstrap error:", error);
        await sendTelegramMessage(chatId, "❌ حدث خطأ أثناء تفعيل حساب المالك.");
      } else {
        await sendTelegramMessage(
          chatId,
          `👑 <b>مرحباً بك يا دكتور! تم اعتماد هذا الجهاز كـ مسؤول رئيسي (Owner/Admin)</b>\n` +
          `📍 <i>صيدلية د. مها أحمد سليمان — قرية بساط كريم الدين</i>\n` +
          `────────────────────\n` +
          `• الاسم: <b>${displayNameHtml}</b>\n` +
          `• رقم المعرف: <code>${userId}</code>\n` +
          `• الحالة: <b>مفعّل ونشط لاستقبال كل الطلبات (Active 🟢)</b>\n` +
          `────────────────────\n` +
          `✅ <b>الخدمات المفعلة لهاتفك:</b>\n` +
          `1. استقبال إشعارات طلبات الأدوية والروشتات لحظة بلحظة.\n` +
          `2. أزرار اتصال هاتفي مباشر بالمريض، ومحادثة واتساب، وخريطة Google Maps.\n` +
          `3. إشعار فوري عند انضمام أي صيدلي أو مساعد مع أزرار الموافقة بلمسة واحدة.\n` +
          `4. يمكنك كتابة <code>/test</code> في أي وقت لاختبار جاهزية البوت.`
        );
      }
      return new Response(JSON.stringify({ ok: true }), { status: 200 });
    }

    // -------------------------------------------------------------------------
    // 2. TEST BOT CONNECTION & NOTIFICATIONS: /test
    // -------------------------------------------------------------------------
    if (text === "/test" || text.startsWith("/test ")) {
      const { data: admin } = await supabase
        .from("telegram_admins")
        .select("role, is_active, display_name")
        .eq("telegram_user_id", userId)
        .maybeSingle();

      if (admin && admin.is_active) {
        await sendTelegramMessage(
          chatId,
          `🌿 <b>صـيـدلـيـة د. مـهـا أحـمـد سـلـيـمـان</b>\n` +
          `📍 <i>فرع قرية بساط كريم الدين</i>\n` +
          `────────────────────\n` +
          `🟢 <b>فحص الاتصال والإشعارات — ناجح 100%!</b>\n` +
          `────────────────────\n` +
          `• الاسم: <b>${displayNameHtml}</b>\n` +
          `• المعرف: <code>${userId}</code>\n` +
          `• الصفة: <b>${admin.role === "owner" ? "👑 مالك رئيسي (Owner)" : "👤 مسؤول معتمد (Admin)"}</b>\n` +
          `• حالة الإشعارات: <b>نشطة ومتصلة بالكامل (Active 🟢)</b>\n` +
          `────────────────────\n` +
          `🚀 <i>أي طلب أدوية أو روشتة جديدة من التطبيق ستصلك هنا فوراً مع زر الاتصال المباشر بالمريض وخريطة التوصيل.</i>`
        );
      } else {
        await sendTelegramMessage(
          chatId,
          `⚠️ <b>حسابك غير مفعّل حالياً لاستلام الإشعارات.</b>\n\n` +
          `لتفعيل هذا الهاتف واستلام كل الطلبات فوراً، تواصل مع مالك صيدلية د. مها لاعتماد حسابك بعد كتابة /start.`
        );
      }
      return new Response(JSON.stringify({ ok: true }), { status: 200 });
    }

    // -------------------------------------------------------------------------
    // 3. HELP COMMAND: /help
    // -------------------------------------------------------------------------
    if (text === "/help" || text.startsWith("/help ")) {
      await sendTelegramMessage(
        chatId,
        `🌿 <b>صـيـدلـيـة د. مـهـا أحـمـد سـلـيـمـان</b>\n` +
        `📖 <b>دليل أوامر البوت ولوحة التحكم:</b>\n` +
        `────────────────────\n` +
        `• <code>/test</code> — فحص اتصال البوت والتأكد من استقبال الإشعارات\n` +
        `• <code>/admins</code> — عرض قائمة مسؤولي وصيادلة الصيدلية المعتمدين\n` +
        `• <code>/approve [معرف]</code> — تفعيل صيدلي أو موظف جديد يدوياً\n` +
        `• <code>/deactivate [معرف]</code> — إيقاف استلام الإشعارات لحساب معين\n` +
        `• <code>/start</code> — بدء التسجيل أو عرض الحالة الحالية للحساب\n` +
        `• <code>/makeowner</code> — ترقية حساب لمالك رئيسي (للمالك فقط)\n` +
        `────────────────────\n` +
        `📍 <i>خدمة قرية بساط كريم الدين — رعاية صيدلانية متكاملة</i>`
      );
      return new Response(JSON.stringify({ ok: true }), { status: 200 });
    }

    // -------------------------------------------------------------------------
    // 4. ONBOARDING: /start
    // -------------------------------------------------------------------------
    if (text === "/start" || text.startsWith("/start ")) {
      const parts = text.split(" ");
      const maybeToken = parts[1];

      // If the owner token is passed via start: /start <token>
      if (maybeToken && validOwnerTokens.includes(maybeToken)) {
        await supabase.from("telegram_admins").upsert(
          {
            telegram_user_id: userId,
            telegram_chat_id: chatId,
            display_name: displayName,
            role: "owner",
            is_active: true,
            approved_at: new Date().toISOString(),
          },
          { onConflict: "telegram_user_id" }
        );
        await sendTelegramMessage(
          chatId,
          `👑 <b>مرحباً بك يا دكتور! تم تفعيل هذا الهاتف كـ مسؤول رئيسي (Owner/Admin)!</b>\n\n` +
          `• الاسم: <b>${displayNameHtml}</b>\n` +
          `• المعرف: <code>${userId}</code>\n\n` +
          `✅ <b>حسابك نشط الآن لاستلام كافة إشعارات الطلبات والروشتات وروابط الموقع فوراً ♾️.</b>`
        );
        return new Response(JSON.stringify({ ok: true }), { status: 200 });
      }
      const { data: existingAdmin } = await supabase
        .from("telegram_admins")
        .select("id, role, is_active")
        .eq("telegram_user_id", userId)
        .maybeSingle();

      if (existingAdmin) {
        if (existingAdmin.is_active) {
          const roleBadge = existingAdmin.role === "owner" ? "👑 مالك رئيسي (Owner)" : "👤 مسؤول معتمد (Admin)";
          await sendTelegramMessage(
            chatId,
            `✅ <b>أهلاً بك مجدداً في صيدلية د. مها!</b>\n` +
            `• صفتك: <b>${roleBadge}</b>\n` +
            `• رقم المعرف: <code>${userId}</code>\n\n` +
            `حسابك مفعّل بالكامل وستصلك إشعارات كافة الطلبات والروشتات فوراً.`
          );
        } else {
          await sendTelegramMessage(
            chatId,
            `⏳ <b>مرحباً بك!</b>\n` +
            `حسابك مسجل بالفعل برقم معرف: <code>${userId}</code>.\n` +
            `طلبك حالياً <b>قيد انتظار موافقة مالك الصيدلية</b>، وسيتم تفعيل الإشعارات لك فور اعتماده.`
          );
        }
      } else {
        // Register new user as pending
        await supabase.from("telegram_admins").insert({
          telegram_user_id: userId,
          telegram_chat_id: chatId,
          display_name: displayName,
          role: "admin",
          is_active: false,
        });

        // Reply to the new applicant
        await sendTelegramMessage(
          chatId,
          `👋 <b>مرحباً بك في نظام صيدلية د. مها أحمد سليمان!</b>\n\n` +
          `تم تسجيل طلب انضمامك بنجاح:\n` +
          `• الاسم: <b>${displayNameHtml}</b>\n` +
          `• رقم المعرف: <code>${userId}</code>\n\n` +
          `تم إرسال إشعار فوري لمالك الصيدلية لاعتماد حسابك وتفعيله ⏳.`
        );

        // Fetch all active owners to notify them
        const { data: owners } = await supabase
          .from("telegram_admins")
          .select("telegram_chat_id")
          .eq("role", "owner")
          .eq("is_active", true);

        if (owners && owners.length > 0) {
          // One action per row, short labels, approval above rejection: on a
          // phone two long labels side by side wrap and the two choices end up
          // looking equally weighted.
          const approveMarkup = {
            inline_keyboard: [
              [{ text: "✅ اعتماد الحساب", callback_data: `approve:${userId}` }],
              [{ text: "❌ رفض الطلب", callback_data: `reject:${userId}` }],
            ],
          };

          for (const owner of owners) {
            await sendTelegramMessage(
              owner.telegram_chat_id,
              `🔔 <b>طلب انضمام مسؤول جديد لصيدلية د. مها!</b>\n\n` +
              `• الاسم: <b>${displayNameHtml}</b>\n` +
              `• المعرف (ID): <code>${userId}</code>\n` +
              `• اسم المستخدم: ${message.from?.username ? escapeHtml('@' + message.from.username) : 'لا يوجد'}\n\n` +
              `هل ترغب في اعتماده لاستلام إشعارات الطلبات والروشتات؟`,
              approveMarkup
            );
          }
        }
      }
      return new Response(JSON.stringify({ ok: true }), { status: 200 });
    }

    // -------------------------------------------------------------------------
    // 3. OWNER COMMAND: /approve <ID>
    // -------------------------------------------------------------------------
    if (text.startsWith("/approve")) {
      // Check caller permissions
      const { data: caller } = await supabase
        .from("telegram_admins")
        .select("role, is_active")
        .eq("telegram_user_id", userId)
        .maybeSingle();

      if (!caller || caller.role !== "owner" || !caller.is_active) {
        await sendTelegramMessage(chatId, "❌ هذا الأمر مخصص لمالك الصيدلية فقط.");
        return new Response(JSON.stringify({ ok: true }), { status: 200 });
      }

      const idMatch = text.match(/\d{5,}/);
      const targetId = idMatch ? parseInt(idMatch[0], 10) : NaN;

      if (!targetId || isNaN(targetId)) {
        await sendTelegramMessage(
          chatId,
          "ℹ️ يرجى كتابة معرف المستخدم المطلوب تفعيله، مثال:\n<code>/approve 123456789</code>"
        );
        return new Response(JSON.stringify({ ok: true }), { status: 200 });
      }

      const { data: targetAdmin, error } = await supabase
        .from("telegram_admins")
        .update({
          is_active: true,
          approved_at: new Date().toISOString(),
        })
        .eq("telegram_user_id", targetId)
        .select("display_name, telegram_chat_id")
        .maybeSingle();

      if (error || !targetAdmin) {
        await sendTelegramMessage(chatId, `❌ لم يتم العثور على مسؤول برقم المعرف: <code>${targetId}</code>.`);
      } else {
        await sendTelegramMessage(
          chatId,
          `✅ <b>تم تفعيل حساب المسؤول بنجاح!</b>\n• الاسم: <b>${escapeHtml(targetAdmin.display_name)}</b>\n• المعرف: <code>${targetId}</code>\n• الحالة: نشط لاستلام الإشعارات ♾️`
        );

        if (targetAdmin.telegram_chat_id) {
          await sendTelegramMessage(
            targetAdmin.telegram_chat_id,
            `🎉 <b>مبروك! تم تفعيل حسابك كمسؤول!</b>\n` +
            `تمت موافقة مالك صيدلية د. مها أحمد سليمان على تفعيل حسابك.\n` +
            `ستصلك الآن إشعارات الطلبات والروشتات وروابط خرائط Google فوراً 🚀.`
          );
        }
      }
      return new Response(JSON.stringify({ ok: true }), { status: 200 });
    }

    // -------------------------------------------------------------------------
    // 4. OWNER COMMAND: /admins OR /list
    // -------------------------------------------------------------------------
    if (text === "/admins" || text === "/list" || text === "/users") {
      const { data: caller } = await supabase
        .from("telegram_admins")
        .select("role, is_active")
        .eq("telegram_user_id", userId)
        .maybeSingle();

      if (!caller || caller.role !== "owner" || !caller.is_active) {
        await sendTelegramMessage(chatId, "❌ هذا الأمر مخصص لمالك الصيدلية فقط.");
        return new Response(JSON.stringify({ ok: true }), { status: 200 });
      }

      const { data: allAdmins } = await supabase
        .from("telegram_admins")
        .select("*")
        .order("is_active", { ascending: false })
        .order("created_at", { ascending: true });

      if (!allAdmins || allAdmins.length === 0) {
        await sendTelegramMessage(chatId, "لا يوجد مسجلين حالياً.");
        return new Response(JSON.stringify({ ok: true }), { status: 200 });
      }

      let responseText = `👥 <b>قائمة مسؤولي صيدلية د. مها (${allAdmins.length}):</b>\n\n`;
      allAdmins.forEach((adm, idx) => {
        const isOwner = adm.role === "owner";
        const icon = isOwner ? "👑" : adm.is_active ? "✅" : "⏳";
        const statusText = isOwner ? "مالك رئيسي (Owner)" : adm.is_active ? "مفعّل ونشط" : "قيد الانتظار";

        responseText += `${idx + 1}. ${icon} <b>${escapeHtml(adm.display_name)}</b>\n`;
        responseText += `   • المعرف: <code>${adm.telegram_user_id}</code>\n`;
        responseText += `   • الحالة: ${statusText}\n\n`;
      });

      responseText += `💡 <i>لتفعيل أي مسؤول قيد الانتظار، اكتب:</i>\n<code>/approve [المعرف]</code>`;

      await sendTelegramMessage(chatId, responseText);
      return new Response(JSON.stringify({ ok: true }), { status: 200 });
    }

    // -------------------------------------------------------------------------
    // 5. OWNER COMMAND: /deactivate <ID> OR /reject <ID>
    // -------------------------------------------------------------------------
    if (text.startsWith("/deactivate") || text.startsWith("/reject")) {
      const { data: caller } = await supabase
        .from("telegram_admins")
        .select("role, is_active")
        .eq("telegram_user_id", userId)
        .maybeSingle();

      if (!caller || caller.role !== "owner" || !caller.is_active) {
        await sendTelegramMessage(chatId, "❌ هذا الأمر مخصص لمالك الصيدلية فقط.");
        return new Response(JSON.stringify({ ok: true }), { status: 200 });
      }

      const idMatch = text.match(/\d{5,}/);
      const targetId = idMatch ? parseInt(idMatch[0], 10) : NaN;

      if (!targetId || isNaN(targetId)) {
        await sendTelegramMessage(chatId, "يرجى كتابة رقم المعرف، مثال:\n<code>/deactivate 123456789</code>");
        return new Response(JSON.stringify({ ok: true }), { status: 200 });
      }

      // Turning off your own account, or the last active owner, locks the bot
      // for good: nobody left could approve, deactivate or promote anyone.
      if (targetId === userId) {
        await sendTelegramMessage(
          chatId,
          "❌ مش ممكن تلغي تفعيل حسابك انت.\nلو عايز تسيب الإدارة، فعّل مالك تاني الأول بـ <code>/makeowner</code>."
        );
        return new Response(JSON.stringify({ ok: true }), { status: 200 });
      }

      const { data: target } = await supabase
        .from("telegram_admins")
        .select("role, is_active, display_name")
        .eq("telegram_user_id", targetId)
        .maybeSingle();

      if (!target) {
        await sendTelegramMessage(
          chatId,
          `❌ مفيش مسؤول بالمعرف: <code>${targetId}</code>.\nاكتب <code>/admins</code> تشوف المعرفات الصح.`
        );
        return new Response(JSON.stringify({ ok: true }), { status: 200 });
      }

      if (target.role === "owner" && target.is_active) {
        const { count } = await supabase
          .from("telegram_admins")
          .select("id", { count: "exact", head: true })
          .eq("role", "owner")
          .eq("is_active", true);

        if ((count ?? 0) <= 1) {
          await sendTelegramMessage(
            chatId,
            "❌ ده آخر مالك مفعّل. لو وقفته، مفيش حد هيقدر يعتمد أو يوقف حد تاني.\nفعّل مالك تاني الأول بـ <code>/makeowner</code>."
          );
          return new Response(JSON.stringify({ ok: true }), { status: 200 });
        }
      }

      const { data: updated } = await supabase
        .from("telegram_admins")
        .update({ is_active: false })
        .eq("telegram_user_id", targetId)
        .select("display_name")
        .maybeSingle();

      if (!updated) {
        await sendTelegramMessage(
          chatId,
          `❌ مش قادر أوقف المعرف: <code>${targetId}</code>. جرّب تاني.`
        );
        return new Response(JSON.stringify({ ok: true }), { status: 200 });
      }

      await sendTelegramMessage(
        chatId,
        `⚠️ تم إلغاء تفعيل <b>${escapeHtml(updated.display_name)}</b> (<code>${targetId}</code>) ومش هتوصله إشعارات.`
      );
      return new Response(JSON.stringify({ ok: true }), { status: 200 });
    }

    // -------------------------------------------------------------------------
    // 6. OWNER COMMAND: /makeowner <ID> (Promote another phone/user to Owner)
    // -------------------------------------------------------------------------
    if (text.startsWith("/makeowner")) {
      const { data: caller } = await supabase
        .from("telegram_admins")
        .select("role, is_active")
        .eq("telegram_user_id", userId)
        .maybeSingle();

      if (!caller || caller.role !== "owner" || !caller.is_active) {
        await sendTelegramMessage(chatId, "❌ هذا الأمر مخصص لمالك الصيدلية فقط.");
        return new Response(JSON.stringify({ ok: true }), { status: 200 });
      }

      const idMatch = text.match(/\d{5,}/);
      const targetId = idMatch ? parseInt(idMatch[0], 10) : NaN;

      if (!targetId || isNaN(targetId)) {
        await sendTelegramMessage(chatId, "يرجى كتابة رقم المعرف، مثال:\n<code>/makeowner 123456789</code>");
        return new Response(JSON.stringify({ ok: true }), { status: 200 });
      }

      const { data: targetAdmin } = await supabase
        .from("telegram_admins")
        .update({ role: "owner", is_active: true })
        .eq("telegram_user_id", targetId)
        .select("display_name, telegram_chat_id")
        .maybeSingle();

      if (!targetAdmin) {
        await sendTelegramMessage(chatId, `❌ لم يتم العثور على مستخدم برقم المعرف: <code>${targetId}</code>.`);
      } else {
        await sendTelegramMessage(
          chatId,
          `👑 <b>تمت ترقية الحساب إلى مالك رئيسي (Owner)!</b>\n• الاسم: <b>${escapeHtml(targetAdmin.display_name)}</b>\n• المعرف: <code>${targetId}</code>`
        );
        if (targetAdmin.telegram_chat_id) {
          await sendTelegramMessage(
            targetAdmin.telegram_chat_id,
            `👑 <b>أهلاً بك! تمت ترقية حسابك إلى مالك رئيسي (Owner) في صيدلية د. مها!</b>\nأصبح لديك الآن كامل صلاحيات الإدارة واعتماد المسؤولين الجدد.`
          );
        }
      }
      return new Response(JSON.stringify({ ok: true }), { status: 200 });
    }

    // Default response for unhandled messages. Someone already on the team who
    // mistyped a command gets pointed at /help instead of being asked to
    // register all over again.
    const { data: fallbackAdmin } = await supabase
      .from("telegram_admins")
      .select("is_active")
      .eq("telegram_user_id", userId)
      .maybeSingle();

    await sendTelegramMessage(
      chatId,
      fallbackAdmin?.is_active
        ? `ℹ️ الأمر غير معروف.\nاكتب /help لعرض كل الأوامر المتاحة.`
        : `ℹ️ هذا البوت مخصص لإشعارات صيدلية د. مها أحمد سليمان.\n` +
          `إذا كنت من فريق الصيدلية أو التوصيل، اكتب /start لتسجيل حسابك.`
    );

    return new Response(JSON.stringify({ ok: true }), { status: 200 });
  } catch (err: any) {
    console.error("Webhook processing error:", err);
    return new Response(JSON.stringify({ error: err.message }), {
      status: 500,
      headers: { "Content-Type": "application/json" },
    });
  }
});
