import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "npm:@supabase/supabase-js@2";

const TELEGRAM_API_URL = "https://api.telegram.org/bot";

function escapeHtml(str: string | null | undefined): string {
  if (!str) return "";
  return String(str)
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .replace(/"/g, "&quot;")
    .replace(/'/g, "&#39;");
}

function cleanPhoneInfo(rawPhone: string | null | undefined): {
  clean: string;
  intl: string;
  display: string;
} {
  if (!rawPhone) {
    return { clean: "", intl: "", display: "غير محدد" };
  }
  const digits = String(rawPhone).replace(/[^0-9]/g, "");
  let clean = digits;
  if (digits.startsWith("20") && digits.length === 12) {
    clean = "0" + digits.substring(2);
  } else if (digits.length === 10 && !digits.startsWith("0")) {
    clean = "0" + digits;
  }
  const intl = clean.startsWith("0")
    ? "+20" + clean.substring(1)
    : (digits.startsWith("20") ? "+" + digits : "+20" + clean);
  const display = clean.length === 11
    ? `${clean.substring(0, 4)} ${clean.substring(4, 7)} ${clean.substring(7)}`
    : clean;
  return { clean, intl, display };
}

Deno.serve(async (req: Request) => {
  const reqUrl = new URL(req.url);

  // 1. Direct Phone Call Handler: opens phone dialer immediately on mobile/desktop
  if (req.method === "GET") {
    const action = reqUrl.searchParams.get("action");
    const rawPhone = reqUrl.searchParams.get("phone") || "";
    let cleanPhone = rawPhone.replace(/[^0-9+]/g, "");
    if (!cleanPhone.startsWith("+") && cleanPhone.startsWith("20")) {
      cleanPhone = "+" + cleanPhone;
    } else if (!cleanPhone.startsWith("+") && cleanPhone.startsWith("0")) {
      cleanPhone = "+20" + cleanPhone.substring(1);
    } else if (!cleanPhone.startsWith("+") && cleanPhone.length > 0) {
      cleanPhone = "+20" + cleanPhone;
    }

    if (action === "call" && cleanPhone) {
      return new Response(null, {
        status: 302,
        headers: {
          "Location": `tel:${cleanPhone}`,
          "Cache-Control": "no-store, no-cache, must-revalidate",
        },
      });
    }

    return new Response(JSON.stringify({ status: "online", service: "notify-admins" }), {
      status: 200,
      headers: { "Content-Type": "application/json" },
    });
  }

  if (req.method !== "POST") {
    return new Response(JSON.stringify({ error: "Method not allowed" }), {
      status: 405,
      headers: { "Content-Type": "application/json" },
    });
  }

  const supabaseUrl = Deno.env.get("SUPABASE_URL");
  const supabaseServiceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  const botToken = Deno.env.get("TELEGRAM_BOT_TOKEN");

  if (!supabaseUrl || !supabaseServiceRoleKey || !botToken) {
    return new Response(JSON.stringify({ error: "Missing server configuration or bot token" }), {
      status: 500,
      headers: { "Content-Type": "application/json" },
    });
  }

  // Authentication: this endpoint holds the service role key, can update orders
  // and can message the pharmacy staff, so only our own server-side code may
  // call it. The anon key ships inside the app and is public, so it proves
  // nothing; the client reaches this endpoint through order-event instead.
  const authHeader = req.headers.get("authorization") || "";
  if (authHeader !== `Bearer ${supabaseServiceRoleKey}`) {
    return new Response(JSON.stringify({ error: "Unauthorized" }), {
      status: 401,
      headers: { "Content-Type": "application/json" },
    });
  }

  const supabase = createClient(supabaseUrl, supabaseServiceRoleKey);

  try {
    const body = await req.json();
    const order_id = body.order_id;
    const uuidPattern =
      /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

    if (!order_id || typeof order_id !== "string" || !uuidPattern.test(order_id)) {
      return new Response(
        JSON.stringify({ error: "order_id must be the UUID of a real order" }),
        { status: 400, headers: { "Content-Type": "application/json" } }
      );
    }
    const event_type = body.event_type || "order_created";
    const isDeliveredEvent = event_type === "delivered";

    let order: any = null;
    let items: any[] = [];
    let prescriptions: any[] = [];

    // 1. Try to fetch from database if order_id is provided
    if (order_id) {
      const { data: orderData } = await supabase
        .from("orders")
        .select("*")
        .eq("id", order_id)
        .maybeSingle();

      if (orderData) {
        order = orderData;

        // Fetch Order Items
        const { data: itemData } = await supabase
          .from("order_items")
          .select("medicine_name, quantity, customer_notes")
          .eq("order_id", order_id);
        items = itemData || [];

        // Fetch ALL Prescriptions & Medicine Box Photos attached to this order
        const { data: rxList } = await supabase
          .from("prescriptions")
          .select("*")
          .eq("order_id", order_id)
          .order("uploaded_at", { ascending: true });
        prescriptions = rxList || [];

        // If delivered event, update order status in database
        if (isDeliveredEvent) {
          await supabase
            .from("orders")
            .update({
              status: "delivered",
              updated_at: new Date().toISOString(),
            })
            .eq("id", order_id);
        }
      }
    }

    // 2. No fallback order. Building one from the request body let any caller
    //    put words in the pharmacy's mouth inside the staff Telegram chat.
    if (!order) {
      return new Response(JSON.stringify({ error: "Order not found" }), {
        status: 404,
        headers: { "Content-Type": "application/json" },
      });
    }

    // 3. Fetch All Active Approved Administrators (Unlimited)
    const { data: activeAdmins, error: adminErr } = await supabase
      .from("telegram_admins")
      .select("id, telegram_chat_id, display_name")
      .eq("is_active", true);

    if (adminErr || !activeAdmins || activeAdmins.length === 0) {
      console.warn("No active Telegram administrators found to notify.");
      return new Response(
        JSON.stringify({ success: false, message: "No active admins registered" }),
        { status: 200, headers: { "Content-Type": "application/json" } }
      );
    }

    // 4. Format Contact Details & Google Maps Link
    const phoneInfo = cleanPhoneInfo(order.customer_phone);
    const safePhone = escapeHtml(phoneInfo.clean || order.customer_phone);
    const safeIntlPhone = escapeHtml(phoneInfo.intl);

    let mapsUrl: string | null = null;
    if (order.delivery_address) {
      const coordsMatch = order.delivery_address.match(/(-?\d+\.\d+)[,\s]+(-?\d+\.\d+)/);
      if (coordsMatch) {
        mapsUrl = `https://maps.google.com/?q=${coordsMatch[1]},${coordsMatch[2]}`;
      } else {
        mapsUrl = `https://maps.google.com/?q=${encodeURIComponent(
          order.delivery_address.trim()
        )}`;
      }
    }

    // Direct Action URLs:
    // 1. Direct Phone Call URL (Redirects cleanly via 302 to tel: schema)
    const callUrl = `${supabaseUrl}/functions/v1/notify-admins?action=call&phone=${encodeURIComponent(phoneInfo.intl)}`;

    // 2. Direct WhatsApp Chat
    const whatsappNum = phoneInfo.clean.startsWith("0") ? phoneInfo.clean.substring(1) : phoneInfo.clean;
    const whatsappUrl = `https://wa.me/20${whatsappNum}`;

    const inlineKeyboard: any[][] = [];

    // 3 Buttons Requested by User:
    // Button 1: WhatsApp Chat
    if (phoneInfo.clean) {
      inlineKeyboard.push([
        {
          text: "💬 واتساب المريض",
          url: whatsappUrl,
        },
      ]);
    }

    // Button 2: Direct Phone Call
    if (phoneInfo.clean) {
      inlineKeyboard.push([
        {
          text: "📞 اتصال بالمريض",
          url: callUrl,
        },
      ]);
    }

    // Button 3: Location Map
    if (mapsUrl && order.order_type === "delivery" && !isDeliveredEvent) {
      inlineKeyboard.push([
        {
          text: "📍 عنوان التوصيل",
          url: mapsUrl,
        },
      ]);
    }

    const replyMarkup = inlineKeyboard.length > 0 ? { inline_keyboard: inlineKeyboard } : undefined;

    // Format Arabic Notification Message
    const cairoDate = new Date().toLocaleString("ar-EG", {
      timeZone: "Africa/Cairo",
      dateStyle: "medium",
      timeStyle: "short",
    });

    let itemsText = "<i>لم يتم تحديد أصناف محددة</i>";
    if (items && items.length > 0) {
      itemsText = items
        .map(
          (item, idx) =>
            `${idx + 1}. <b>${escapeHtml(item.medicine_name)}</b> (الكمية: ${Math.max(1, parseInt(item.quantity || 1, 10))})${
              item.customer_notes ? ` - <i>ملاحظة: ${escapeHtml(item.customer_notes)}</i>` : ""
            }`
        )
        .join("\n");
    }

    const orderTypeText =
      order.order_type === "delivery"
        ? "🛵 <b>طريقة الاستلام:</b> توصيل منزلي في قرية بساط كريم الدين"
        : "🏬 <b>طريقة الاستلام:</b> استلام من الصيدلية (فرع بساط كريم الدين)";

    const addressText =
      order.order_type === "delivery"
        ? `📍 <b>عنوان التوصيل:</b> ${escapeHtml(order.delivery_address)}${
            mapsUrl && !isDeliveredEvent ? `\n🔗 <b>رابط الخريطة:</b> <a href="${escapeHtml(mapsUrl)}">اضغط هنا لفتح الخريطة</a>` : ""
          }`
        : `📍 <b>مكان الاستلام:</b> صيدلية د. مها - قرية بساط كريم الدين`;

    const notesText = order.customer_notes
      ? `📝 <b>اسم الدواء / ملاحظات العميل:</b>\n<code>${escapeHtml(order.customer_notes)}</code>`
      : `📝 <b>ملاحظات العميل:</b> <i>لم يتم كتابة ملاحظات إضافية</i>`;

    const safeOrderNumber = escapeHtml(order.order_number);
    const safeCustomerName = escapeHtml(order.customer_name);

    // MESSAGE TEMPLATE: Delivered Event VS New Order Alert
    // Note: Phone number is printed once in clean standard format so Telegram detects it
    // as a clickable phone entity that opens the native phone dialer directly when tapped!
    const notificationMessage = isDeliveredEvent
      ? `🌿 <b>صـيـدلـيـة د. مـهـا أحـمـد سـلـيـمـان</b>
📍 <i>بساط كريم الدين — خدمة التوصيل السريع</i>
────────────────────
🎉 <b>تـأكـيـد اسـتـلام وتـسـلـيـم الأوردر</b> ✅
────────────────────
📦 <b>رقم الأوردر:</b> <code>#${safeOrderNumber}</code>
👤 <b>اسم المريض:</b> <b>${safeCustomerName}</b>
📞 <b>هاتف المريض:</b> <b>${safeIntlPhone}</b>
${orderTypeText}
${addressText}
⏰ <b>توقيت التسليم الفعلي:</b> ${cairoDate}
────────────────────
💊 <b>الأدوية التي تم تسليمها:</b>
${itemsText}
────────────────────
✨ <i>تم إغلاق الأوردر وتسليم العلاج للمريض في قرية بساط كريم الدين بنجاح. بارك الله فيكم وسدد خطاكم! 👏</i>`
      : `🌿 <b>صـيـدلـيـة د. مـهـا أحـمـد سـلـيـمـان</b>
📍 <i>قرية بساط كريم الدين — خدمة وتوصيل فوري</i>
────────────────────
🔔 <b>إشـعـار طـلـب أدوية جـديـد</b> 🔔
────────────────────
📦 <b>رقم الأوردر:</b> <code>#${safeOrderNumber}</code>
👤 <b>اسم المريض:</b> <b>${safeCustomerName}</b>
📞 <b>هاتف المريض:</b> <b>${safeIntlPhone}</b>
${orderTypeText}
${addressText}
⏰ <b>توقيت الطلب:</b> ${cairoDate}
────────────────────
💊 <b>تفاصيل الأدوية والروشتة المطلوبة:</b>
${notesText}
${items && items.length > 0 ? `\n📋 <b>قائمة الأصناف:</b>\n${itemsText}` : ""}
────────────────────
${
  prescriptions.length > 0
    ? `📸 <b>الصور المرفقة:</b> تم إرفاق (${prescriptions.length}) صورة للروشتة / علب الدواء أدناه ⬇️\n────────────────────\n`
    : (order.customer_notes
        ? `📝 <b>طلب دواء بالاسم:</b> مسجل بالاسم/الوصف المكتوب أعلاه.\n────────────────────\n`
        : "ℹ️ <i>طلب مباشر من الكتالوج بدون صور مرفقة.</i>\n────────────────────\n")
}👩‍⚕️ <b>توجيه الصيدلي:</b> يُرجى مراجعة الأصناف والتواصل هاتفياً مع المريض لتأكيد التجهيز والتوصيل فوراً.`;

    // 5. Download prescription images if available (only for new order alerts)
    interface DownloadedRx {
      bytes: ArrayBuffer;
      signedUrl: string;
      filename: string;
      mimeType: string;
      index: number;
    }
    const downloadedRxList: DownloadedRx[] = [];

    if (!isDeliveredEvent && prescriptions.length > 0) {
      for (let i = 0; i < prescriptions.length; i++) {
        const rx = prescriptions[i];
        if (!rx.private_storage_path) continue;
        try {
          const { data: signedData } = await supabase.storage
            .from("prescriptions")
            .createSignedUrl(rx.private_storage_path, 60 * 60 * 24 * 7); // 7 days
          const signedUrl = signedData?.signedUrl || "";

          const { data: fileData, error: downloadErr } = await supabase.storage
            .from("prescriptions")
            .download(rx.private_storage_path);

          if (!downloadErr && fileData) {
            const bytes = await fileData.arrayBuffer();
            const ext = rx.original_filename?.split(".").pop() || "jpg";
            downloadedRxList.push({
              bytes,
              signedUrl,
              filename: rx.original_filename || `rx_${i + 1}_${safeOrderNumber}.${ext}`,
              mimeType: rx.mime_type || "image/jpeg",
              index: i + 1,
            });
          } else {
            console.error("Failed to download prescription image:", rx.private_storage_path, downloadErr);
          }
        } catch (e) {
          console.error("Storage download exception:", e);
        }
      }
    }

    // 6. Atomic Deduplication Lock: Guarantee exactly ONE message per order (strictly non-duplicate)
    const effectiveOrderKey = order.order_number || order_id || order.id;
    const lockKey = `${effectiveOrderKey}_${event_type}`;
    const { data: lockAcquired, error: lockErr } = await supabase.rpc("acquire_notification_lock", {
      p_lock_key: lockKey,
      p_ttl_seconds: 60,
    });

    if (lockAcquired === false) {
      console.log(`[Atomic Lock] Order #${safeOrderNumber} (${event_type}) is already being processed or was dispatched. Skipping duplicate!`);
      return new Response(
        JSON.stringify({
          success: true,
          deduplicated: true,
          order_number: order.order_number,
          message: "Single notification enforced: already dispatched.",
        }),
        { status: 200, headers: { "Content-Type": "application/json" } }
      );
    }

    const results = [];
    const isValidUuid =
      typeof order.id === "string" &&
      /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(order.id);

    function safeCaption(text: string, maxLen = 980): string {
      if (text.length <= maxLen) return text;

      let truncated = text.substring(0, maxLen);

      // If we cut in the middle of an HTML tag (< or </), strip back to before the tag
      const lastLt = truncated.lastIndexOf("<");
      const lastGt = truncated.lastIndexOf(">");
      if (lastLt > lastGt) {
        truncated = truncated.substring(0, lastLt);
      }

      // Find all unclosed tags and auto-close them to preserve valid HTML
      const openTags: string[] = [];
      const tagRegex = /<\/?([a-zA-Z0-9]+)(?:\s+[^>]*)*>/g;
      let match;
      while ((match = tagRegex.exec(truncated)) !== null) {
        const isClosing = match[0].startsWith("</");
        const tagName = match[1].toLowerCase();
        if (isClosing) {
          const lastIndex = openTags.lastIndexOf(tagName);
          if (lastIndex !== -1) {
            openTags.splice(lastIndex, 1);
          }
        } else {
          openTags.push(tagName);
        }
      }

      let closed = truncated + "...";
      while (openTags.length > 0) {
        const tag = openTags.pop();
        closed += `</${tag}>`;
      }
      return closed;
    }

    for (const admin of activeAdmins) {
      let isSuccess = false;
      let telegramMsgId: number | null = null;
      let errMsg: string | null = null;

      try {
        if (!isDeliveredEvent && downloadedRxList.length > 0) {
          // A. Prescription Order -> EXACTLY ONE Unified Telegram Message
          // File + Complete Order Details as Caption + 3 Action Buttons attached directly underneath.
          // A PDF prescription, or an image past Telegram's photo ceiling, goes
          // as a document; sendPhoto would reject both and fall back to a text
          // message with no prescription at all.
          const primaryPhoto = downloadedRxList[0];
          const asDocument = primaryPhoto.mimeType === "application/pdf" ||
            primaryPhoto.bytes.byteLength > 10 * 1024 * 1024;
          const endpoint = asDocument ? "sendDocument" : "sendPhoto";
          const fileField = asDocument ? "document" : "photo";
          const photoFormData = new FormData();
          photoFormData.append("chat_id", String(admin.telegram_chat_id));
          photoFormData.append("caption", safeCaption(notificationMessage));
          photoFormData.append("parse_mode", "HTML");
          photoFormData.append("protect_content", "true");
          if (replyMarkup) {
            photoFormData.append("reply_markup", JSON.stringify(replyMarkup));
          }
          photoFormData.append(
            fileField,
            new Blob([primaryPhoto.bytes], { type: primaryPhoto.mimeType }),
            primaryPhoto.filename
          );

          const photoRes = await fetch(`${TELEGRAM_API_URL}${botToken}/${endpoint}`, {
            method: "POST",
            body: photoFormData,
          });
          const photoJson = await photoRes.json();
          if (photoJson.ok) {
            isSuccess = true;
            telegramMsgId = photoJson.result.message_id;
          } else {
            console.warn(`${endpoint} with caption failed, fallback to single text message:`, photoJson);
            // Single Message Fallback: Send complete text order with 3 buttons (strictly 1 message)
            const textPayload: any = {
              chat_id: admin.telegram_chat_id,
              text: notificationMessage,
              parse_mode: "HTML",
              protect_content: true,
            };
            if (replyMarkup) textPayload.reply_markup = replyMarkup;

            const tgRes = await fetch(`${TELEGRAM_API_URL}${botToken}/sendMessage`, {
              method: "POST",
              headers: { "Content-Type": "application/json" },
              body: JSON.stringify(textPayload),
            });
            const tgJson = await tgRes.json();
            if (tgJson.ok) {
              isSuccess = true;
              telegramMsgId = tgJson.result.message_id;
            } else {
              errMsg = photoJson.description || tgJson.description || `${endpoint}/sendMessage failed`;
            }
          }
        } else {
          // B. Text-only Order (or Delivered Event) -> EXACTLY ONE Clean Text Message with Action Buttons
          const textPayload: any = {
            chat_id: admin.telegram_chat_id,
            text: notificationMessage,
            parse_mode: "HTML",
            protect_content: true,
          };
          if (replyMarkup) {
            textPayload.reply_markup = replyMarkup;
          }

          const tgRes = await fetch(`${TELEGRAM_API_URL}${botToken}/sendMessage`, {
            method: "POST",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify(textPayload),
          });

          const tgJson = await tgRes.json();
          if (tgJson.ok) {
            isSuccess = true;
            telegramMsgId = tgJson.result.message_id;
          } else {
            errMsg = tgJson.description || "sendMessage failed";
          }
        }
      } catch (sendErr: any) {
        errMsg = sendErr.message;
        console.error(`Error notifying admin ${admin.display_name}:`, sendErr);
      }

      // Record in notification_logs if order.id is valid UUID
      if (isValidUuid) {
        await supabase.from("notification_logs").insert({
          order_id: order.id,
          telegram_chat_id: admin.telegram_chat_id,
          notification_type: isDeliveredEvent
            ? "order_delivered"
            : (prescriptions.length > 0
              ? (prescriptions[0]?.mime_type === "application/pdf"
                ? "prescription_document"
                : "prescription_photo")
              : "order_alert"),
          delivery_status: isSuccess ? "delivered" : "failed",
          telegram_message_id: telegramMsgId,
          error_message: errMsg,
          sent_at: isSuccess ? new Date().toISOString() : null,
        });
      }

      results.push({
        admin: admin.display_name,
        status: isSuccess ? "delivered" : "failed",
        error: errMsg,
      });
    }

    return new Response(
      JSON.stringify({
        success: true,
        order_number: order.order_number,
        event_type: event_type,
        recipients_count: activeAdmins.length,
        results: results,
      }),
      { status: 200, headers: { "Content-Type": "application/json" } }
    );
  } catch (err: any) {
    console.error("notify-admins failed:", err);
    return new Response(JSON.stringify({ error: err.message }), {
      status: 500,
      headers: { "Content-Type": "application/json" },
    });
  }
});
