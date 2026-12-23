import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constants/app_constants.dart';

class WhatsAppHelper {
  WhatsAppHelper._();

  /// Opens WhatsApp conversation with Dr. Maha Pharmacy (01034677545)
  static Future<void> openWhatsApp({
    BuildContext? context,
    String? message,
  }) async {
    final text = message ??
        'السلام عليكم، أرغب في الاستفسار من صيدلية د. مها (بساط كريم الدين)';
    final encoded = Uri.encodeComponent(text);
    final uri = Uri.parse('${AppConstants.whatsappLink}?text=$encoded');

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched && context != null && context.mounted) {
        _showFallbackDialog(context);
      }
    } catch (_) {
      if (context != null && context.mounted) {
        _showFallbackDialog(context);
      }
    }
  }

  /// Direct Phone Call to Pharmacy
  static Future<void> makePhoneCall({BuildContext? context}) async {
    final uri = Uri.parse('tel:${AppConstants.directPhone}');
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context != null && context.mounted) {
        _showFallbackDialog(context);
      }
    } catch (_) {
      if (context != null && context.mounted) {
        _showFallbackDialog(context);
      }
    }
  }

  /// Displays a choice dialog asking the user: WhatsApp or Phone call?
  static void showContactChoiceModal(BuildContext context, {String? defaultMessage}) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      backgroundColor: Colors.white,
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: Color(0xFFE8F5E9),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.phone_in_talk_rounded,
                        color: Color(0xFF105B45),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'صيدلية د. مها • تواصل مباشر',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF105B45),
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            '01034677545 • قرية بساط كريم الدين',
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFF757575),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const Divider(height: 24),
                const Text(
                  'اختر طريقة التواصل المناسبة:',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF212121),
                  ),
                ),
                const SizedBox(height: 16),

                // زر الواتساب
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF25D366),
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 2,
                  ),
                  onPressed: () {
                    Navigator.pop(ctx);
                    openWhatsApp(context: context, message: defaultMessage);
                  },
                  icon: const Icon(Icons.chat_bubble_rounded, color: Colors.white, size: 20),
                  label: const Text(
                    'محادثة واتساب فورية (01034677545)',
                    style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(height: 10),

                // زر الاتصال الهاتفي
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF105B45),
                    minimumSize: const Size.fromHeight(48),
                    side: const BorderSide(color: Color(0xFF105B45), width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pop(ctx);
                    makePhoneCall(context: context);
                  },
                  icon: const Icon(Icons.phone_in_talk_rounded, size: 20),
                  label: const Text(
                    'اتصال هاتفي مباشر (01034677545)',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static void _showFallbackDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.chat_bubble_rounded, color: Color(0xFF25D366)),
            SizedBox(width: 8),
            Text(
              'واتساب صيدلية د. مها',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'رقم واتساب والتواصل المباشر مع الصيدلية:',
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF81C784)),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppConstants.whatsappDisplay,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1B5E20),
                      letterSpacing: 1.2,
                    ),
                  ),
                  Icon(Icons.copy_rounded, color: Color(0xFF2E7D32), size: 20),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(
                const ClipboardData(text: AppConstants.whatsappDisplay),
              );
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('تم نسخ رقم الواتساب: 01034677545'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            child: const Text('نسخ الرقم'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF25D366),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('حسناً',
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
