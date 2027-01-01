import 'dart:ui' show FontFeature, ImageFilter;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../models/category.dart';
import '../../models/medicine.dart';
import '../../models/occasion.dart';
import '../../models/order.dart';
import '../../state/app_state.dart';
import '../../state/cart_state.dart';
import '../../state/catalog_state.dart';
import '../../state/occasion_state.dart';
import '../../state/order_state.dart';
import '../../widgets/medicine_card.dart';
import '../../widgets/occasion_banner.dart';
import '../../widgets/quick_order_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isQuickOrderOpen = false;
  bool _greetingChecked = false;

  /// The greeting is shown once per occasion, after the frame is up.
  void _maybeShowGreeting(OccasionState occasions, bool isArabic) {
    if (_greetingChecked) return;
    if (!occasions.loaded) return;
    _greetingChecked = true;
    if (!occasions.showGreeting) return;
    final occasion = occasions.live!;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      // Marked after the frame so the state change never lands mid-build.
      occasions.markGreetingShown();
      await showDialog<void>(
        context: context,
        builder: (ctx) => Dialog(
          backgroundColor: AppColors.surfaceContainerLowest,
          insetPadding: const EdgeInsets.symmetric(horizontal: 28),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusCard),
            side: const BorderSide(color: AppColors.hairline),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.auto_awesome_rounded,
                      color: AppColors.accent, size: 22),
                ),
                const SizedBox(height: 14),
                Text(
                  occasion.name(isArabic),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onSurface),
                ),
                if (occasion.message(isArabic).trim().isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    occasion.message(isArabic),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 13.5,
                        height: 1.5,
                        color: AppColors.onSurfaceVariant),
                  ),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: Text(isArabic ? 'شكراً' : 'Thanks'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final catalogState = context.watch<CatalogState>();
    final cartState = context.watch<CartState>();
    final orderState = context.watch<OrderState>();
    final occasions = context.watch<OccasionState>();
    _maybeShowGreeting(occasions, appState.isArabic);
    final activeOrder = orderState.activeOrder;
    final isArabic = appState.isArabic;
    final categories = CategoryItem.sampleCategories
        .where((c) => c.slug != 'all')
        .toList();
    final medicines = Medicine.sampleCatalog;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        color: AppColors.onSurface,
        backgroundColor: AppColors.surfaceContainerLowest,
        onRefresh: () async {
          await Future<void>.delayed(const Duration(milliseconds: 600));
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (occasions.showBanner)
                      OccasionBanner(
                        occasion: occasions.live!,
                        isArabic: isArabic,
                        onDismiss: occasions.dismissBanner,
                      ),
                    _HeroCard(
                      isArabic: isArabic,
                      activeOrder: activeOrder,
                      cartState: cartState,
                      onTap: () => appState.setTab(activeOrder != null ? 3 : 2),
                    ),
                    const SizedBox(height: 18),
                    _QuickActions(
                      isArabic: isArabic,
                      cartCount: cartState.totalItemCount,
                      quickOrderOpen: _isQuickOrderOpen,
                      onPrescription: () => appState.setTab(1),
                      onQuickOrder: () =>
                          setState(() => _isQuickOrderOpen = !_isQuickOrderOpen),
                      onCart: () => appState.setTab(2),
                    ),
                    if (_isQuickOrderOpen) ...[
                      const SizedBox(height: 14),
                      QuickOrderSheet(
                        onClose: () =>
                            setState(() => _isQuickOrderOpen = false),
                      ),
                    ],
                    const SizedBox(height: 26),
                    _SectionHeader(
                      title: isArabic ? 'الأقسام' : 'Departments',
                      action: isArabic ? 'الكل' : 'See all',
                      onAction: () => appState.setTab(1),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final cat = categories[index];
                    return _Pill(
                      label: cat.localizedName(isArabic),
                      selected:
                          catalogState.selectedCategorySlug == cat.slug,
                      onTap: () {
                        catalogState.setSelectedCategory(cat.slug);
                        appState.setTab(1);
                      },
                    );
                  },
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 26, 20, 12),
              sliver: SliverToBoxAdapter(
                child: _SectionHeader(
                  title: isArabic ? 'أدوية موثقة' : 'Verified medicines',
                  action: isArabic ? 'عرض الكل' : 'See all',
                  onAction: () => appState.setTab(1),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.62,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) => MedicineCard(medicine: medicines[index]),
                  childCount: medicines.length,
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                20,
                18,
                20,
                MediaQuery.of(context).viewInsets.bottom > 0
                    ? MediaQuery.of(context).viewInsets.bottom + 110
                    : 110,
              ),
              sliver: SliverToBoxAdapter(child: _TrustStrip(isArabic: isArabic)),
            ),
          ],
        ),
      ),
    );
  }
}

/// One number, enormous, on a glass card with the mark watermarking it.
class _HeroCard extends StatelessWidget {
  final bool isArabic;
  final PharmacyOrder? activeOrder;
  final CartState cartState;
  final VoidCallback onTap;

  const _HeroCard({
    required this.isArabic,
    required this.activeOrder,
    required this.cartState,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final String label;
    final String whole;
    final String fraction;
    final String unit;
    final String caption;
    final String meta;

    if (activeOrder != null) {
      final minutes = _minutesOf(activeOrder!, isArabic);
      label = isArabic ? 'طلبك الحالي' : 'Your order';
      whole = minutes;
      fraction = '';
      unit = isArabic ? 'دقيقة' : 'min';
      caption = isArabic ? 'في الطريق إليك الآن' : 'On its way to you';
      meta = '#${activeOrder!.orderNumber}';
    } else if (cartState.items.isEmpty) {
      label = isArabic ? 'وقت التوصيل' : 'Delivery time';
      whole = '${AppConstants.standardDeliveryMinutes}';
      fraction = '';
      unit = isArabic ? 'دقيقة' : 'min';
      caption = isArabic
          ? 'توصيل مجاني فوق ${AppConstants.freeDeliveryThreshold.round()} ج.م'
          : 'Free over ${AppConstants.freeDeliveryThreshold.round()} EGP';
      meta = isArabic ? 'داخل القرية' : 'In the village';
    } else {
      final amount = cartState.amountRemainingForFreeDelivery;
      final parts = amount.toStringAsFixed(2).split('.');
      label = isArabic ? 'باقي للتوصيل المجاني' : 'Left for free delivery';
      whole = parts.first;
      fraction = '.${parts.last}';
      unit = isArabic ? 'ج.م' : 'EGP';
      caption = isArabic
          ? 'سلتك ${cartState.subtotal.toStringAsFixed(0)} ج.م'
          : 'Cart ${cartState.subtotal.toStringAsFixed(0)} EGP';
      meta = '${cartState.totalItemCount} ${isArabic ? 'أصناف' : 'items'}';
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppTheme.radiusSheet),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.glass,
                borderRadius: BorderRadius.circular(AppTheme.radiusSheet),
                border: Border.all(color: AppColors.glassEdge),
              ),
              child: Stack(
                children: [
                  PositionedDirectional(
                    end: -24,
                    bottom: -34,
                    child: Opacity(
                      opacity: 0.08,
                      child: Image.asset(
                        'assets/images/maha_pharmacy_logo_white.png',
                        width: 200,
                        height: 200,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              label,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              meta,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              whole,
                              style: const TextStyle(
                                fontSize: 56,
                                height: 1.05,
                                fontWeight: FontWeight.w600,
                                letterSpacing: -2.2,
                                color: AppColors.onSurface,
                                fontFeatures: [
                                  FontFeature.tabularFigures(),
                                  FontFeature.slashedZero(),
                                ],
                              ),
                            ),
                            if (fraction.isNotEmpty)
                              Text(
                                fraction,
                                style: const TextStyle(
                                  fontSize: 26,
                                  height: 1.05,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: -0.8,
                                  color: AppColors.onSurfaceVariant,
                                  fontFeatures: [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            const SizedBox(width: 6),
                            Text(
                              unit,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              activeOrder != null
                                  ? Icons.trip_origin_rounded
                                  : Icons.arrow_outward_rounded,
                              size: 13,
                              color: AppColors.accent,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              caption,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: AppColors.accent,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _minutesOf(PharmacyOrder order, bool isArabic) {
    final source =
        isArabic ? order.estimatedArrivalAr : order.estimatedArrivalEn;
    final match = RegExp(r'\d+').firstMatch(source);
    if (match != null) return match.group(0)!;
    return '${order.currentStageIndex + 1}';
  }
}

class _QuickActions extends StatelessWidget {
  final bool isArabic;
  final int cartCount;
  final bool quickOrderOpen;
  final VoidCallback onPrescription;
  final VoidCallback onQuickOrder;
  final VoidCallback onCart;

  const _QuickActions({
    required this.isArabic,
    required this.cartCount,
    required this.quickOrderOpen,
    required this.onPrescription,
    required this.onQuickOrder,
    required this.onCart,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ActionChip(
            icon: Icons.document_scanner_outlined,
            label: isArabic ? 'روشتة' : 'Prescription',
            onTap: onPrescription,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ActionChip(
            icon: Icons.bolt_outlined,
            label: isArabic ? 'طلب سريع' : 'Quick order',
            active: quickOrderOpen,
            onTap: onQuickOrder,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ActionChip(
            icon: Icons.shopping_bag_outlined,
            label: cartCount > 0 ? (isArabic ? 'السلة · $cartCount' : 'Cart · $cartCount') : (isArabic ? 'السلة' : 'Cart'),
            onTap: onCart,
          ),
        ),
      ],
    );
  }
}

class _ActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;

  const _ActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active
          ? AppColors.surfaceContainerHigh
          : AppColors.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusChip),
        side: BorderSide(
          color: active ? AppColors.onSurface.withValues(alpha: 0.22) : AppColors.hairline,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.radiusChip),
        onTap: onTap,
        child: SizedBox(
          height: 48,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Icon(icon, size: 15, color: AppColors.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String action;
  final VoidCallback onAction;

  const _SectionHeader({
    required this.title,
    required this.action,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
            color: AppColors.onSurface,
          ),
        ),
        GestureDetector(
          onTap: onAction,
          behavior: HitTestBehavior.opaque,
          child: Text(
            action,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _Pill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.onSurface : AppColors.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusPill),
        side: BorderSide(
          color: selected ? AppColors.onSurface : AppColors.hairline,
        ),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: selected ? AppColors.background : AppColors.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

class _TrustStrip extends StatelessWidget {
  final bool isArabic;

  const _TrustStrip({required this.isArabic});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Row(
        children: [
          const Text(
            '5.0',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.6,
              color: AppColors.onSurface,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: List.generate(
                  5,
                  (_) => const Icon(Icons.star_rounded,
                      size: 11, color: AppColors.accent),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                isArabic
                    ? 'أكثر من 850 تقييم من أهالي القرية'
                    : '850+ reviews from the village',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppTheme.radiusPill),
              border: Border.all(color: AppColors.hairline),
            ),
            child: Text(
              isArabic ? 'مرخصة' : 'Licensed',
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
