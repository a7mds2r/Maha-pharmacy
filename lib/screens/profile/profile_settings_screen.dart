import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/whatsapp_helper.dart';
import '../../state/app_state.dart';
import '../../state/order_state.dart';
import '../../widgets/pharmacy_logo.dart';
import '../admin/admin_dashboard_screen.dart';
import '../onboarding/onboarding_screen.dart';

class ProfileSettingsScreen extends StatelessWidget {
  const ProfileSettingsScreen({super.key});

  // PIN for the local pharmacist-dashboard preview, set at build time:
  //   flutter run --dart-define=ADMIN_PREVIEW_PIN=your-pin
  // This is NOT a security control. The value ships inside the app, so anyone
  // holding a build can read it. The dashboard behind it renders demo data
  // only; real orders reach the pharmacy through Telegram.
  static const String _adminPreviewPin =
      String.fromEnvironment('ADMIN_PREVIEW_PIN');

  void _showAdminPinDialog(BuildContext context, AppState appState) {
    final pinController = TextEditingController();
    final isArabic = appState.isArabic;

    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: AppColors.surfaceContainerLowest,
        title: Row(
          children: [
            const Icon(Icons.security_rounded,
                color: AppColors.onSurface, size: 24),
            const SizedBox(width: 8),
            Text(
              isArabic
                  ? 'معاينة لوحة الصيدلي (بيانات تجريبية)'
                  : 'Pharmacist dashboard preview (demo data)',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isArabic
                  ? 'دي معاينة محلية للوحة الصيدلي، مش بوابة آمنة: اللي جواها بيانات تجريبية، والطلبات الحقيقية بتوصل على تليجرام. الرمز بيتحدد وقت البناء (ADMIN_PREVIEW_PIN).'
                  : 'Local preview of the pharmacist dashboard, not a security gate: it shows demo data and real orders arrive in Telegram. The PIN is set at build time (ADMIN_PREVIEW_PIN).',
              style: const TextStyle(
                  fontSize: 12, color: AppColors.onSurfaceVariant),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: pinController,
              obscureText: true,
              keyboardType: TextInputType.number,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'PIN Code',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: const Icon(Icons.lock_outline_rounded),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: Text(isArabic ? 'إلغاء' : 'Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.onSurface,
              foregroundColor: AppColors.onAccent,
            ),
            onPressed: () {
              if (_adminPreviewPin.isEmpty) {
                Navigator.pop(dialogCtx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: AppColors.error,
                    content: Text(
                      isArabic
                          ? 'المعاينة مش مفعّلة في البناء ده. ابنِ التطبيق بـ --dart-define=ADMIN_PREVIEW_PIN=الرمز.'
                          : 'Preview is not enabled in this build. Build with --dart-define=ADMIN_PREVIEW_PIN=your-pin.',
                    ),
                  ),
                );
                return;
              }
              if (pinController.text.trim() == _adminPreviewPin) {
                Navigator.pop(dialogCtx);
                Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (_) => const AdminDashboardScreen()),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: AppColors.error,
                    content: Text(
                      isArabic
                          ? 'الرمز غير صحيح! حاول مجدداً.'
                          : 'Invalid PIN!',
                    ),
                  ),
                );
              }
            },
            child: Text(
              isArabic ? 'دخول' : 'Access',
              style: const TextStyle(
                  color: AppColors.onAccent, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _showPrivacyPolicy(BuildContext context, bool isArabic) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: const BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.outlineVariant,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              isArabic
                  ? 'سياسة الخصوصية وأمان البيانات'
                  : 'Privacy & Medical Data Policy',
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.onSurface),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: SingleChildScrollView(
                child: Text(
                  isArabic
                      ? 'تلتزم صيدلية د. مها أحمد سليمان بأعلى معايير حماية الخصوصية الدوائية وسرية المرضى وفقاً للقانون واللوائح الطبية المصرية.\n\n'
                          '١. حفظ البيانات: تُحفظ كافة الروشتات والملفات الطبية في بيئة مشفرة ومؤمنة تماماً.\n'
                          '٢. سرية التشخيص: لا يتم مشاركة أي معلومات علاجية أو وصفات طبية مع أي أطراف تجارية أو إعلانية.\n'
                          '٣. الحفظ المبرد: نضمن جودة وسلامة الأدوية الحساسة أثناء النقل والتخزين بدرجات حرارة مطابقة لكتالوج منظمة الصحة العالمية.\n'
                          '٤. إشراف صيدلي مباشر: كل استشارة أو بديل دوائي يخضع لإشراف صيدلي معتمد وبموافقة المريض الخطية أو الهاتفية الصريحة.'
                      : 'Dr. Maha Soliman Pharmacy adheres to the highest medical confidentiality and clinical privacy standards in compliance with healthcare regulations.\n\n'
                          '1. Secure Storage: All prescriptions and health records are stored encrypted.\n'
                          '2. Diagnostic Privacy: Medical data is never shared with third-party advertisers.\n'
                          '3. Cold-Chain Assurance: Temperature-sensitive medications are monitored in transport.\n'
                          '4. Pharmacist Supervision: Every dosage check is validated by certified pharmacists.',
                  style: const TextStyle(
                      fontSize: 13,
                      height: 1.6,
                      color: AppColors.onSurfaceVariant),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.onSurface,
                  foregroundColor: AppColors.onAccent,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () => Navigator.pop(ctx),
                child: Text(
                  isArabic ? 'إغلاق' : 'Close',
                  style: const TextStyle(
                      color: AppColors.onAccent, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final orderState = context.watch<OrderState>();
    final isArabic = appState.isArabic;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Screen Header
              Text(
                isArabic ? 'الملف الشخصي والإعدادات' : 'Profile & Settings',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 16),

              // Patient Card
              Container(
                decoration: BoxDecoration(
                  color: AppColors.onSurface,
                  borderRadius: BorderRadius.circular(20),
                  gradient: AppColors.heroMeshGradient,
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x00000000),
                      blurRadius: 16,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    // Avatar
                    Container(
                      width: 58,
                      height: 58,
                      decoration: const BoxDecoration(
                        color: AppColors.secondaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.person_rounded,
                          size: 32,
                          color: AppColors.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    // Details
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                appState.userName,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.tertiaryFixed,
                                  borderRadius: BorderRadius.circular(100),
                                ),
                                child: Text(
                                  isArabic ? 'ملف المريض' : 'Patient File',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.onTertiaryFixed,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          // Left-to-right so the leading + stays in front.
                          const Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              '+20 109 923 8914',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.onSurfaceFixedDim,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isArabic
                                ? 'الفرع المفضل: قرية بساط كريم الدين'
                                : 'Preferred Branch: Besat Karim El-Din Village',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.onSurfaceFixed,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // 1. Language Switcher Card (First-Class Feature)
              _buildSectionHeader(
                  isArabic ? 'اللغة والاتجاه' : 'Language & Direction'),
              Container(
                decoration: _cardDecoration(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.translate_rounded,
                                color: AppColors.onSurface, size: 22),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isArabic
                                      ? 'لغة التطبيق'
                                      : 'Application Language',
                                  style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  isArabic
                                      ? 'التبديل الفوري بين العربية والإنجليزية'
                                      : 'Switch between Arabic (RTL) & English (LTR)',
                                  style: const TextStyle(
                                      fontSize: 11, color: AppColors.outline),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              backgroundColor: isArabic
                                  ? AppColors.onSurface
                                  : Colors.transparent,
                              foregroundColor: isArabic
                                  ? AppColors.onAccent
                                  : AppColors.onSurfaceVariant,
                              side: BorderSide(
                                  color: isArabic
                                      ? AppColors.onSurface
                                      : AppColors.hairline),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            onPressed: () {
                              if (!isArabic) appState.toggleLanguage();
                            },
                            child: const Text('العربية (RTL)',
                                style: TextStyle(fontWeight: FontWeight.w700)),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              backgroundColor: !isArabic
                                  ? AppColors.onSurface
                                  : Colors.transparent,
                              foregroundColor: !isArabic
                                  ? AppColors.onAccent
                                  : AppColors.onSurfaceVariant,
                              side: BorderSide(
                                  color: !isArabic
                                      ? AppColors.onSurface
                                      : AppColors.hairline),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            onPressed: () {
                              if (isArabic) appState.toggleLanguage();
                            },
                            child: const Text('English (LTR)',
                                style: TextStyle(fontWeight: FontWeight.w700)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // 2. Orders & Addresses
              _buildSectionHeader(
                  isArabic ? 'طلباتي وعناويني' : 'Orders & Addresses'),
              Container(
                decoration: _cardDecoration(),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.history_rounded,
                          color: AppColors.onSurface),
                      title: Text(
                          isArabic ? 'تاريخ الطلبات السابقة' : 'Order History',
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w600)),
                      subtitle: Text(
                          '${orderState.allOrders.length} ${isArabic ? "طلب مسجل" : "Orders"}',
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.outline)),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => appState.setTab(2),
                    ),
                    const Divider(height: 1, indent: 56),
                    ListTile(
                      leading: const Icon(Icons.location_on_outlined,
                          color: AppColors.onSurface),
                      title: Text(
                          isArabic ? 'العناوين المحفوظة' : 'Saved Addresses',
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w600)),
                      subtitle: Text(
                          isArabic
                              ? 'قرية بساط كريم الدين - الشارع الرئيسي بجوار المسجد الكبير'
                              : 'Besat Karim El-Din Village - Main St.',
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.outline)),
                      trailing: const Icon(Icons.edit_outlined, size: 18),
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                              content: Text(isArabic
                                  ? 'العنوان الافتراضي مفعّل للشحن السريع'
                                  : 'Default address active for fast delivery')),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // 3. Contact & Direct Pharmacist Consultation
              _buildSectionHeader(isArabic
                  ? 'التواصل المباشر مع الصيدلية'
                  : 'Direct Pharmacy Contact'),
              Container(
                decoration: _cardDecoration(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: const BoxDecoration(
                            color: AppColors.secondaryContainer,
                            shape: BoxShape.circle,
                          ),
                          child: ClipOval(
                            child: Image.network(
                              AppConstants.drMahaPortraitUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(
                                  Icons.person,
                                  color: AppColors.onSurface),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isArabic
                                    ? 'د. مها أحمد سليمان'
                                    : 'Dr. Maha Ahmed Soliman',
                                style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.onSurface),
                              ),
                              Text(
                                isArabic
                                    ? 'المدير الصيدلي المسؤول • ترخيص وزارة الصحة'
                                    : 'Supervising Pharmacist • MoH Licensed',
                                style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.onSurface,
                              foregroundColor: AppColors.onAccent,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(vertical: 11),
                            ),
                            icon: const Icon(Icons.chat_bubble_rounded,
                                color: AppColors.onAccent, size: 18),
                            label: Text(
                              isArabic ? 'واتساب الصيدلية' : 'WhatsApp',
                              style: const TextStyle(
                                  color: AppColors.onAccent,
                                  fontWeight: FontWeight.bold),
                            ),
                            onPressed: () {
                              WhatsAppHelper.openWhatsApp(
                                context: context,
                                message: isArabic
                                    ? 'السلام عليكم د. مها، أرغب في الاستفسار من صيدلية بساط كريم الدين'
                                    : 'Hello Dr. Maha Pharmacy',
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              foregroundColor: AppColors.onSurface,
                              side: const BorderSide(color: AppColors.hairline),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(vertical: 11),
                            ),
                            icon: const Icon(Icons.phone_in_talk_rounded,
                                color: AppColors.onSurface, size: 18),
                            label: Text(
                              isArabic ? 'اتصال مباشر' : 'Call Now',
                              style: const TextStyle(
                                  color: AppColors.onSurface,
                                  fontWeight: FontWeight.bold),
                            ),
                            onPressed: () {
                              WhatsAppHelper.makePhoneCall(context: context);
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // 4. Preferences & Accessibility
              _buildSectionHeader(isArabic
                  ? 'التفضيلات وسهولة الاستخدام'
                  : 'Preferences & Accessibility'),
              Container(
                decoration: _cardDecoration(),
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(
                        appState.themeMode == ThemeMode.dark
                            ? Icons.dark_mode_rounded
                            : appState.themeMode == ThemeMode.light
                                ? Icons.light_mode_rounded
                                : Icons.brightness_auto_rounded,
                        color: AppColors.onSurface,
                      ),
                      title: Text(
                        isArabic ? 'المظهر (الدارك واللايت مود)' : 'Theme Mode',
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        appState.themeMode == ThemeMode.system
                            ? (isArabic
                                ? 'تلقائي حسب نوع وإعدادات الهاتف (النظام)'
                                : 'Auto (Matches Phone Setting)')
                            : appState.themeMode == ThemeMode.dark
                                ? (isArabic
                                    ? 'المظهر الداكن (Dark)'
                                    : 'Dark Mode')
                                : (isArabic
                                    ? 'المظهر الفاتح (Light)'
                                    : 'Light Mode'),
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.outline),
                      ),
                      trailing: const Icon(Icons.swap_horiz_rounded),
                      onTap: () => appState.cycleThemeMode(),
                    ),
                    const Divider(height: 1, indent: 56),
                    SwitchListTile(
                      activeThumbColor: AppColors.primary,
                      secondary: const Icon(Icons.notifications_active_outlined,
                          color: AppColors.onSurface),
                      title: Text(
                          isArabic
                              ? 'إشعارات الطلبات والعروض'
                              : 'Order & Offer Notifications',
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w600)),
                      value: appState.notificationsEnabled,
                      onChanged: (val) => appState.toggleNotifications(),
                    ),
                    const Divider(height: 1, indent: 56),
                    SwitchListTile(
                      activeThumbColor: AppColors.primary,
                      secondary: const Icon(Icons.contrast_rounded,
                          color: AppColors.onSurface),
                      title: Text(
                          isArabic
                              ? 'وضع التباين العالي'
                              : 'High Contrast Mode',
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w600)),
                      subtitle: Text(
                          isArabic
                              ? 'تحسين قراءة النصوص لكبار السن'
                              : 'Enhanced legibility for elders',
                          style: const TextStyle(
                              fontSize: 11, color: AppColors.outline)),
                      value: appState.highContrast,
                      onChanged: (val) => appState.toggleHighContrast(),
                    ),
                    const Divider(height: 1, indent: 56),
                    ListTile(
                      leading: const Icon(Icons.replay_rounded,
                          color: AppColors.onSurface),
                      title: Text(
                          isArabic
                              ? 'إعادة عرض شاشات الترحيب'
                              : 'Replay Onboarding Guide',
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w600)),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) => const OnboardingScreen()),
                        );
                      },
                    ),
                    const Divider(height: 1, indent: 56),
                    ListTile(
                      leading: const Icon(Icons.privacy_tip_outlined,
                          color: AppColors.onSurface),
                      title: Text(
                          isArabic
                              ? 'سياسة الخصوصية وأمان البيانات'
                              : 'Privacy & Security Policy',
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w600)),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _showPrivacyPolicy(context, isArabic),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // 5. Pharmacist Admin Portal Entry (Visible only in debug/development mode)
              if (kDebugMode || _adminPreviewPin.isNotEmpty) ...[
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.tertiaryFixed.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.tertiaryFixedDim),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.onSurface,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.admin_panel_settings_rounded,
                            color: AppColors.tertiaryFixed, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isArabic
                                  ? 'لوحة تحكم الصيدلي'
                                  : 'Pharmacist Admin Dashboard',
                              style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.onSurface),
                            ),
                            Text(
                              isArabic
                                  ? 'معاينة محلية ببيانات تجريبية (وضع التطوير فقط)'
                                  : 'Local preview with demo data (development builds only)',
                              style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.onSurface,
                          foregroundColor: AppColors.onAccent,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () => _showAdminPinDialog(context, appState),
                        child: Text(
                          isArabic ? 'فتح' : 'Open',
                          style: const TextStyle(
                              color: AppColors.onAccent, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
              ],

              // Official Brand Identity & Signature
              Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                        color: AppColors.outlineVariant.withValues(alpha: 0.3)),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x00000000),
                        blurRadius: 14,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const PharmacyLogo(
                    size: 52,
                    variant: PharmacyLogoVariant.vertical,
                    showSubtitle: true,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  isArabic
                      ? 'الترخيص الصيدلاني: SP-49201 • قرية بساط كريم الدين'
                      : 'Pharmacy License: SP-49201 • Besat Karim El-Din Village',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppColors.outline,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: AppColors.onSurface,
        ),
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: AppColors.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppColors.hairline),
      boxShadow: const [
        BoxShadow(
          color: Color(0x00000000),
          blurRadius: 10,
          offset: Offset(0, 3),
        ),
      ],
    );
  }
}
