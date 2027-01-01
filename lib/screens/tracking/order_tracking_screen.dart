import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/whatsapp_helper.dart';
import '../../state/app_state.dart';
import '../../state/order_state.dart';
import '../../widgets/app_top_header.dart';
import '../../widgets/pharmacy_logo.dart';
import '../../widgets/quick_order_sheet.dart';

class OrderTrackingScreen extends StatefulWidget {
  const OrderTrackingScreen({super.key});

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  int _userRating = 5;
  bool _isSubmittingDelivery = false;
  bool _hasSubmittedReview = false;
  final Set<String> _selectedReviewTags = {
    'توصيل سريع ومباشر',
    'أدوية أصلية وتبريد معتمد',
    'أمانة وتعامل مهني',
  };
  final TextEditingController _reviewCommentController =
      TextEditingController();

  @override
  void dispose() {
    _reviewCommentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.watch<AppState>().isArabic;
    final orderState = context.watch<OrderState>();
    final order = orderState.activeOrder;

    if (order == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: const AppTopHeader(
          showBackButton: false,
        ),
        body: _buildEmptyState(context, isArabic),
      );
    }

    final isDelivered = order.currentStageIndex >= order.stages.length - 1;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppTopHeader(
        showBackButton: true,
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.secondaryContainer,
            borderRadius: BorderRadius.circular(100),
          ),
          child: Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                isArabic ? 'تتبع فوري' : 'Live Tracking',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Header Banner
            Container(
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0E105B45),
                    blurRadius: 14,
                    offset: Offset(0, 3),
                  ),
                ],
                border: Border.all(
                  color: const Color(0x1017231E),
                ),
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Ping Pill & ETA
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (order.requiresAction)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.tertiaryFixed,
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 7,
                                height: 7,
                                decoration: const BoxDecoration(
                                  color: AppColors.tertiary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                context.tr('action_required'),
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.onTertiaryFixedVariant,
                                ),
                              ),
                            ],
                          ),
                        )
                      else if (isDelivered)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.secondaryContainer,
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.check_circle_rounded,
                                  color: AppColors.primary, size: 14),
                              const SizedBox(width: 4),
                              Text(
                                isArabic
                                    ? 'تم الاستلام بنجاح'
                                    : 'Received Successfully',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.secondaryContainer,
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Text(
                            isArabic
                                ? 'جارٍ التجهيز والتوصيل'
                                : 'In Preparation',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: Text(
                          isDelivered
                              ? (isArabic ? 'تم الاستلام' : 'Received')
                              : order.localizedEstimatedArrival(isArabic),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Order Number & Date
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '#${order.orderNumber}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                      Text(
                        isArabic
                            ? 'قرية بساط كريم الدين'
                            : 'Besat Karim El-Din',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.outline,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),

                  // Patient Name
                  RichText(
                    text: TextSpan(
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.onSurfaceVariant,
                      ),
                      children: [
                        TextSpan(text: '${context.tr('patient_label')} '),
                        TextSpan(
                          text: order.patientName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Clinical Supervisor Pill (Dr. Maha Ahmed Soliman)
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.outlineVariant.withValues(alpha: 0.3),
                      ),
                    ),
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      children: [
                        // Dr. Maha Portrait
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
                                Icons.person_rounded,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),

                        // Names & License
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    context.tr('pharmacist_name'),
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.verified_rounded,
                                    size: 15,
                                    color: AppColors.primary,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${context.tr('supervising_pharmacist')} • ${context.tr('license_num')}',
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: AppColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Reviewed Badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.secondaryContainer,
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Text(
                            isArabic
                                ? (order.currentStageIndex >= 2
                                    ? 'تم الفحص'
                                    : 'قيد المراجعة')
                                : (order.currentStageIndex >= 2
                                    ? 'Reviewed'
                                    : 'In review'),
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Pharmacist Action Required Card (if active)
            if (order.requiresAction) ...[
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: AppColors.tertiaryFixed,
                    width: 2,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x18D6ED73),
                      blurRadius: 16,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.contact_support_rounded,
                          color: AppColors.primary,
                          size: 22,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          order.actionTitleAr != null && isArabic
                              ? order.actionTitleAr!
                              : (order.actionTitleEn ??
                                  context.tr('action_card_title')),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      order.actionDescAr != null && isArabic
                          ? order.actionDescAr!
                          : (order.actionDescEn ??
                              context.tr('action_card_desc')),
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.onSurface,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Decision Buttons
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.brandMagenta,
                              foregroundColor: Colors.white,
                              minimumSize: const Size.fromHeight(42),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () {
                              orderState.resolvePharmacistAction(
                                  approved: true);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  backgroundColor: const Color(0xFF105B45),
                                  content: Text(
                                    isArabic
                                        ? 'تمت إضافة كارت قياس الضغط مجاناً وتأكيد الطلب'
                                        : 'BP log card added and order confirmed',
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                              );
                            },
                            child: Text(
                              context.tr('action_approve'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(42),
                              side: const BorderSide(
                                color: AppColors.outlineVariant,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () {
                              orderState.resolvePharmacistAction(
                                  approved: false);
                            },
                            child: Text(
                              context.tr('action_decline'),
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // 8-Stage Visual Stepper Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.timeline_rounded,
                      size: 20,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      context.tr('journey_title'),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onSurface,
                      ),
                    ),
                  ],
                ),
                Text(
                  '${isArabic ? "المرحلة" : "Stage"} ${order.currentStageIndex + 1} / ${order.stages.length}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Stepper List
            Container(
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x08105B45),
                    blurRadius: 10,
                    offset: Offset(0, 2),
                  ),
                ],
                border: Border.all(
                  color: const Color(0x1017231E),
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Column(
                children: List.generate(order.stages.length, (index) {
                  final stage = order.stages[index];
                  final isLast = index == order.stages.length - 1;

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Node Icon & Connecting Line
                      Column(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: stage.isCompleted
                                  ? AppColors.primary
                                  : (stage.isCurrent
                                      ? AppColors.tertiaryFixed
                                      : AppColors.surfaceContainerHigh),
                              shape: BoxShape.circle,
                              boxShadow: stage.isCurrent
                                  ? [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.08),
                                        blurRadius: 6,
                                        offset: const Offset(0, 2),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Center(
                              child: stage.isCompleted
                                  ? const Icon(
                                      Icons.check_rounded,
                                      size: 16,
                                      color: Colors.white,
                                    )
                                  : (stage.isCurrent
                                      ? Container(
                                          width: 10,
                                          height: 10,
                                          decoration: const BoxDecoration(
                                            color: AppColors.primary,
                                            shape: BoxShape.circle,
                                          ),
                                        )
                                      : Text(
                                          stage.stageNumber.toString(),
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.outline,
                                          ),
                                        )),
                            ),
                          ),
                          if (!isLast)
                            Container(
                              width: 2,
                              height: 32,
                              color: stage.isCompleted
                                  ? AppColors.primary
                                  : AppColors.surfaceContainerHigh,
                            ),
                        ],
                      ),
                      const SizedBox(width: 12),

                      // Stage Title & Timestamp
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    stage.localizedTitle(isArabic),
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight:
                                          stage.isCurrent || stage.isCompleted
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                      color: stage.isCurrent
                                          ? AppColors.primary
                                          : (stage.isCompleted
                                              ? AppColors.onSurface
                                              : AppColors.outline),
                                    ),
                                  ),
                                  Text(
                                    stage.localizedTime(isArabic),
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: stage.isCurrent
                                          ? AppColors.primary
                                          : AppColors.outline,
                                      fontWeight: stage.isCurrent
                                          ? FontWeight.w700
                                          : FontWeight.normal,
                                    ),
                                  ),
                                ],
                              ),
                              if (stage.localizedNote(isArabic) != null) ...[
                                const SizedBox(height: 2),
                                Text(
                                  stage.localizedNote(isArabic)!,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.secondary,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
            const SizedBox(height: 20),

            // =================================================================
            // DIRECT PHARMACY SERVICE & TELEGRAM DELIVERY CARD
            // (Courier removed, direct pharmacy supervision & owner alert)
            // =================================================================
            Container(
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(18),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x08105B45),
                    blurRadius: 10,
                    offset: Offset(0, 2),
                  ),
                ],
                border: Border.all(
                  color: const Color(0x1017231E),
                ),
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.2),
                          ),
                        ),
                        child: const PharmacyLogo(
                          size: 38,
                          variant: PharmacyLogoVariant.iconOnly,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isArabic
                                  ? 'صيدلية د. مها أحمد سليمان'
                                  : 'Dr. Maha Soliman Pharmacy',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                            Text(
                              isArabic
                                  ? 'إدارة التوصيل والمتابعة المباشرة • قرية بساط كريم الدين'
                                  : 'Direct Delivery Management • Besat Village',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 20),

                  // A. Delivery Confirmation Button (Sends Telegram alert to Owner!)
                  if (!isDelivered) ...[
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandMagenta,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 1.5,
                      ),
                      onPressed: _isSubmittingDelivery
                          ? null
                          : () async {
                              final messenger = ScaffoldMessenger.of(context);
                              setState(() => _isSubmittingDelivery = true);
                              await orderState.markOrderAsDelivered();
                              if (!mounted) return;
                              setState(() => _isSubmittingDelivery = false);

                              messenger.showSnackBar(
                                SnackBar(
                                  backgroundColor: const Color(0xFF105B45),
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  content: Row(
                                    children: [
                                      const Icon(Icons.check_circle_rounded,
                                          color: Color(0xFF4EE1A0), size: 22),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          isArabic
                                              ? 'تم استلام الطلب بنجاح وإشعار إدارة الصيدلية'
                                              : 'Order received and pharmacy notified',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                      icon: _isSubmittingDelivery
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(Icons.check_circle_rounded,
                              color: AppColors.tertiaryFixed, size: 22),
                      label: Text(
                        _isSubmittingDelivery
                            ? (isArabic
                                ? 'جارٍ إشعار المالك على تليجرام...'
                                : 'Notifying Owner...')
                            : (isArabic
                                ? 'تأكيد استلام الطلب'
                                : 'Confirm Received'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ] else ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color:
                            AppColors.secondaryContainer.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.verified_rounded,
                              color: AppColors.primary, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              isArabic
                                  ? 'تم استلام هذا الطلب وتأكيد تسليمه للصيدلية'
                                  : 'Order received and delivery confirmed',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // B. Pharmacy Direct Contact Buttons (WhatsApp & Call)
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(
                              color: AppColors.primary,
                              width: 1.2,
                            ),
                            minimumSize: const Size.fromHeight(42),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () {
                            WhatsAppHelper.makePhoneCall(context: context);
                          },
                          icon:
                              const Icon(Icons.phone_in_talk_rounded, size: 16),
                          label: Text(
                            isArabic ? 'اتصال بالصيدلية' : 'Call Pharmacy',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF25D366),
                            foregroundColor: Colors.white,
                            minimumSize: const Size.fromHeight(42),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () {
                            WhatsAppHelper.openWhatsApp(
                              context: context,
                              message: isArabic
                                  ? 'السلام عليكم د. مها، أود الاستفسار عن حالة طلبي رقم: #${order.orderNumber}'
                                  : 'Hello Dr. Maha, inquiry regarding order #${order.orderNumber}',
                            );
                          },
                          icon: const Icon(Icons.chat_bubble_rounded, size: 16),
                          label: Text(
                            isArabic ? 'واتساب الصيدلية' : 'WhatsApp Chat',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // =================================================================
            // POSITIVE REVIEWS & SERVICE RATING CARD (تقييمات إيجابية)
            // =================================================================
            Container(
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(18),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0A105B45),
                    blurRadius: 12,
                    offset: Offset(0, 3),
                  ),
                ],
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.15),
                ),
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.star_rounded,
                              color: Color(0xFFFFB300), size: 22),
                          const SizedBox(width: 6),
                          Text(
                            isArabic
                                ? 'تقييم خدمة صيدلية د. مها'
                                : 'Service Rating',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.onSurface,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF8E1),
                          borderRadius: BorderRadius.circular(100),
                          border: Border.all(color: const Color(0xFFFFD54F)),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.star,
                                size: 12, color: Color(0xFFFF8F00)),
                            SizedBox(width: 3),
                            Text(
                              '5.0 / 5.0',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFFE65100),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Star Selector (Interactive 1-5 Stars)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      final starValue = index + 1;
                      return IconButton(
                        iconSize: 32,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        onPressed: () {
                          setState(() => _userRating = starValue);
                        },
                        icon: Icon(
                          starValue <= _userRating
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          color: const Color(0xFFFFB300),
                        ),
                      );
                    }),
                  ),
                  Center(
                    child: Text(
                      _userRating == 5
                          ? (isArabic
                              ? 'خدمة ممتازة ومكتملة'
                              : 'Excellent Service')
                          : (isArabic
                              ? 'تقييمك: $_userRating من 5'
                              : 'Rating: $_userRating of 5'),
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Quick Positive Feedback Chips
                  Text(
                    isArabic
                        ? 'ما أكثر ما نال إعجابك؟'
                        : 'What did you like most?',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      'توصيل سريع ومباشر',
                      'أدوية أصلية وتبريد معتمد',
                      'أمانة وتعامل مهني',
                      'استشارة صيدلانية دقيقة',
                      'خدمة استلام لباب المنزل',
                    ].map((tag) {
                      final isSelected = _selectedReviewTags.contains(tag);
                      return FilterChip(
                        label: Text(tag),
                        labelStyle: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.onSurfaceVariant,
                        ),
                        selected: isSelected,
                        selectedColor: AppColors.secondaryContainer,
                        backgroundColor: AppColors.surfaceContainerLow,
                        checkmarkColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(100),
                          side: BorderSide(
                            color: isSelected
                                ? AppColors.primary
                                : Colors.transparent,
                          ),
                        ),
                        onSelected: (val) {
                          setState(() {
                            if (val) {
                              _selectedReviewTags.add(tag);
                            } else {
                              _selectedReviewTags.remove(tag);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 10),

                  // Optional Text Input
                  if (!_hasSubmittedReview) ...[
                    TextField(
                      controller: _reviewCommentController,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF17231E),
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: InputDecoration(
                        hintText: isArabic
                            ? 'اكتب كلمة شكر أو رأيك في الخدمة (اختياري)...'
                            : 'Write a thank you note or feedback (optional)...',
                        hintStyle: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF88968E),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide:
                              const BorderSide(color: Color(0xFFD1DCD6)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Submit Review Button
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandMagenta,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(40),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        setState(() => _hasSubmittedReview = true);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: const Color(0xFF105B45),
                            behavior: SnackBarBehavior.floating,
                            content: Row(
                              children: [
                                const Icon(Icons.favorite_rounded,
                                    color: Color(0xFFFFB300), size: 20),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    isArabic
                                        ? 'شكراً لك، تم تسجيل تقييمك بنجاح'
                                        : 'Thank you, your review has been saved',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                      child: Text(
                        isArabic ? 'إرسال التقييم للصيدلية' : 'Submit Review',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ] else ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color:
                            AppColors.secondaryContainer.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle_rounded,
                              color: AppColors.primary, size: 22),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              isArabic
                                  ? 'شكراً جزيلاً، تم حفظ تقييمك بنجاح'
                                  : 'Thank you, your review was saved successfully',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          TextButton.icon(
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            onPressed: () {
                              setState(() => _hasSubmittedReview = false);
                            },
                            icon: const Icon(Icons.edit_note_rounded,
                                size: 16, color: AppColors.primary),
                            label: Text(
                              isArabic ? 'تعديل التقييم' : 'Edit Review',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),

            // =================================================================
            // VERIFIED VILLAGE COMMUNITY REVIEWS (آراء أهالي قرية بساط كريم الدين)
            // =================================================================
            Row(
              children: [
                const Icon(Icons.recommend_rounded,
                    color: AppColors.primary, size: 18),
                const SizedBox(width: 6),
                Text(
                  isArabic
                      ? 'آراء وتقييمات أهالي قرية بساط كريم الدين'
                      : 'Verified Besat Karim El-Din Village Reviews',
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Patient's own review shown at the top if submitted
            if (_hasSubmittedReview) ...[
              _buildLocalReviewCard(
                authorName: isArabic
                    ? 'تقييمك الشخصي (طلب معتمد)'
                    : 'Your Review (Verified Order)',
                villageLocation: isArabic
                    ? 'قرية بساط كريم الدين'
                    : 'Besat Karim El-Din Village',
                reviewText: _reviewCommentController.text.trim().isNotEmpty
                    ? _reviewCommentController.text.trim()
                    : (_selectedReviewTags.isNotEmpty
                        ? _selectedReviewTags.join(' • ')
                        : (isArabic
                            ? 'خدمة ممتازة وتوصيل سريع وتبريد ممتاز، شكراً صيدلية دكتورة مها!'
                            : 'Excellent fast delivery service, thank you Dr. Maha Pharmacy!')),
                timeAgo: isArabic ? 'الآن' : 'Just now',
                starRating: _userRating,
                isCurrentUser: true,
              ),
              const SizedBox(height: 8),
            ],

            // 4 Authentic Local Testimonial Cards
            _buildLocalReviewCard(
              authorName:
                  isArabic ? 'الحاج محمد البسيوني' : 'Haj Mohamed El-Basyouni',
              villageLocation: isArabic
                  ? 'قرية بساط كريم الدين (المسجد الكبير)'
                  : 'Besat Karim El-Din (Grand Mosque)',
              reviewText: isArabic
                  ? 'ما شاء الله دكتورة محترمة جداً وأمانة في المعاملة، التوصيل داخل قرية بساط سريع والأدوية واصلة بتبريد ممتاز.'
                  : 'Very respectful doctor and honest treatment. Delivery in Besat Karim El-Din is fast and cold chain is perfect.',
              timeAgo: isArabic ? 'منذ يومين' : '2 days ago',
            ),
            const SizedBox(height: 8),

            _buildLocalReviewCard(
              authorName:
                  isArabic ? 'أستاذ أحمد متولي' : 'Prof. Ahmed Metwally',
              villageLocation: isArabic
                  ? 'قرية بساط كريم الدين (المدخل القبلي)'
                  : 'Besat Karim El-Din Village',
              reviewText: isArabic
                  ? 'التطبيق سهل ومريح جداً، دكتورة مها وفرت علينا أي مشاوير خارج القرية، والروشتة بتوصل لباب بيتنا في بساط في ثلث ساعة.'
                  : 'The app is very easy. Dr. Maha saved us long trips, prescriptions arrive at our door in Besat in 20 minutes.',
              timeAgo: isArabic ? 'منذ 4 أيام' : '4 days ago',
            ),
            const SizedBox(height: 8),

            _buildLocalReviewCard(
              authorName: isArabic ? 'أم أحمد' : 'Om Ahmed',
              villageLocation: isArabic
                  ? 'قرية بساط كريم الدين (الشارع الرئيسي)'
                  : 'Besat Karim El-Din (Main St.)',
              reviewText: isArabic
                  ? 'ربنا يبارك في الدكتورة مها، أدوية الضغط والسكر للوالدة بتوصل بانتظام لباب بيتنا في بساط ومعاملة في قمة الذوق والأمانة.'
                  : 'God bless Dr. Maha. Regular monthly meds for my mother arrive at our door in Besat with great care.',
              timeAgo: isArabic ? 'منذ أسبوع' : '1 week ago',
            ),
            const SizedBox(height: 8),

            _buildLocalReviewCard(
              authorName:
                  isArabic ? 'د. إبراهيم خليل' : 'Dr. Ibrahim Khalil (MD)',
              villageLocation: isArabic
                  ? 'طبيب بشري • قرية بساط كريم الدين'
                  : 'Physician • Besat Karim El-Din Village',
              reviewText: isArabic
                  ? 'صيدلية نموذجية لأهالي قرية بساط كريم الدين في حفظ الدواء والتنظيم، وسرعة توفير النواقص والبدائل العلمية المعتمدة.'
                  : 'Exemplary pharmacy for Besat Karim El-Din in medicine storage, fast dispatch, and verified generic equivalents.',
              timeAgo: isArabic ? 'منذ أسبوعين' : '2 weeks ago',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocalReviewCard({
    required String authorName,
    required String villageLocation,
    required String reviewText,
    required String timeAgo,
    int starRating = 5,
    bool isCurrentUser = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isCurrentUser
            ? AppColors.secondaryContainer.withValues(alpha: 0.35)
            : AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isCurrentUser
              ? AppColors.primary.withValues(alpha: 0.5)
              : const Color(0x1217231E),
          width: isCurrentUser ? 1.5 : 1.0,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06105B45),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: isCurrentUser
                        ? AppColors.primary
                        : AppColors.secondaryContainer,
                    child: isCurrentUser
                        ? const Icon(Icons.person,
                            size: 16, color: Colors.white)
                        : Text(
                            authorName.isNotEmpty ? authorName[0] : 'ع',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            authorName,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.onSurface,
                            ),
                          ),
                          if (isCurrentUser) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'أنت',
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      Text(
                        villageLocation,
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.outline,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Row(
                children: List.generate(
                  starRating,
                  (index) => const Icon(
                    Icons.star_rounded,
                    size: 14,
                    color: Color(0xFFFFB300),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            reviewText,
            style: const TextStyle(
              fontSize: 11.5,
              color: AppColors.onSurface,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 4),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Text(
              timeAgo,
              style: const TextStyle(
                fontSize: 9.5,
                color: AppColors.outline,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, bool isArabic) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.secondaryContainer.withValues(alpha: 0.5),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.2),
                  width: 2,
                ),
              ),
              child: const Icon(
                Icons.receipt_long_rounded,
                size: 48,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              isArabic ? 'لا توجد طلبات جارية حالياً' : 'No Active Orders',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              isArabic
                  ? 'لم تقم بإرسال أي طلبات أدوية حتى الآن. يمكنك طلب دوائك بسهولة أو إرسال روشتتك وسيقوم فريق صيدلية د. مها بتجهيزه وتوصيله فوراً.'
                  : 'You have no orders currently in progress. You can easily order medications or send your prescription, and Dr. Maha team will deliver it immediately.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.onSurfaceVariant,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandMagenta,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (modalCtx) => Padding(
                      padding: EdgeInsets.only(
                        bottom: MediaQuery.of(modalCtx).viewInsets.bottom,
                      ),
                      child: QuickOrderSheet(
                        onClose: () => Navigator.of(modalCtx).pop(),
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.flash_on_rounded,
                    color: Colors.white, size: 20),
                label: Text(
                  isArabic ? 'اطلب دوائك الآن' : 'Order Medicine Now',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary, width: 1.5),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  Provider.of<AppState>(context, listen: false).setTab(1);
                },
                icon: const Icon(Icons.medical_services_outlined, size: 18),
                label: Text(
                  isArabic ? 'تصفح قائمة الأدوية' : 'Browse Medicines',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
