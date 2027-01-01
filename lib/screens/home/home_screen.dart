import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../models/category.dart';
import '../../models/medicine.dart';
import '../../models/order.dart';
import '../../state/app_state.dart';
import '../../state/occasion_state.dart';
import '../../widgets/occasion_banner.dart';
import '../../state/catalog_state.dart';
import '../../state/order_state.dart';
import '../../widgets/medicine_card.dart';
import '../../widgets/pharmacy_logo.dart';
import '../../widgets/quick_order_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isQuickOrderOpen = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeShowGreeting());
  }

  /// Shows the occasion greeting once per occasion, after the first frame so a
  /// dialog route can be pushed without touching the tree mid-build.
  void _maybeShowGreeting() {
    if (!mounted) return;
    final occasionState = context.read<OccasionState>();
    if (!occasionState.showGreeting) return;
    final occasion = occasionState.live;
    if (occasion == null) return;
    occasionState.markGreetingShown();
    final isArabic = context.read<AppState>().isArabic;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(occasion.name(isArabic)),
        content: Text(occasion.message(isArabic)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(isArabic ? 'شكراً' : 'Thanks'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final catalogState = context.watch<CatalogState>();
    final orderState = context.watch<OrderState>();
    final occasionState = context.watch<OccasionState>();
    final activeOrder = orderState.activeOrder;
    final isArabic = appState.isArabic;
    final categories = CategoryItem.sampleCategories;
    final medicines = Medicine.sampleCatalog;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            await Future.delayed(const Duration(milliseconds: 600));
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(
              16,
              12,
              16,
              MediaQuery.of(context).viewInsets.bottom > 0
                  ? MediaQuery.of(context).viewInsets.bottom + 100
                  : 40,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Greeting, Location, & Notification Bar
                _buildHeaderGreeting(context, appState, isArabic),
                const SizedBox(height: 16),

                // Live occasion strip, if the pharmacy has one running.
                if (occasionState.showBanner && occasionState.live != null)
                  OccasionBanner(
                    occasion: occasionState.live!,
                    isArabic: isArabic,
                    onDismiss: occasionState.dismissBanner,
                  ),

                // 2. Search & Smart Scanner
                _buildSearchBar(context, catalogState, appState),
                const SizedBox(height: 18),

                // 3. Editorial Apothecary Hero Banner
                _buildHeroBanner(context, isArabic, appState),
                const SizedBox(height: 14),

                // Quick Order Drawer (Collapsible)
                if (_isQuickOrderOpen) ...[
                  QuickOrderSheet(
                    onClose: () => setState(() => _isQuickOrderOpen = false),
                  ),
                  const SizedBox(height: 16),
                ],

                // 4. Live Pharmacy Order Tracker Card (if active order exists)
                if (activeOrder != null) ...[
                  _buildActiveOrderLiveCard(
                      context, isArabic, appState, activeOrder),
                  const SizedBox(height: 16),
                ],

                // 5. Healthcare Departments
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        context.tr('departments'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppColors.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: () => appState.setTab(1),
                      child: Text(
                        context.tr('view_all'),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.secondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Category Pills Row
                SizedBox(
                  height: 42,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final cat = categories[index];
                      final isSelected =
                          catalogState.selectedCategorySlug == cat.slug;
                      return ChoiceChip(
                        showCheckmark: false,
                        avatar: Icon(
                          cat.icon,
                          size: 16,
                          color: isSelected
                              ? AppColors.brandMagenta
                              : AppColors.primary,
                        ),
                        label: Text(
                          cat.localizedName(isArabic),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? AppColors.brandMagenta
                                : AppColors.onSurfaceVariant,
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: AppColors.brandMagenta.withValues(alpha: 0.12),
                        backgroundColor: AppColors.surfaceContainerLowest,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(100),
                          side: BorderSide(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.outlineVariant
                                    .withValues(alpha: 0.4),
                          ),
                        ),
                        onSelected: (val) {
                          catalogState.setSelectedCategory(cat.slug);
                          appState.setTab(1);
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),

                // 6. Featured Clinical Products Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          const Icon(
                            Icons.verified_rounded,
                            size: 18,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              isArabic
                                  ? 'أدوية موثقة ومعتمدة'
                                  : 'Verified Medications',
                              style: const TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.onSurface,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color:
                            AppColors.secondaryContainer.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Text(
                        isArabic ? 'صيدلية مرخصة' : 'Licensed',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Product Grid (2 columns)
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.65,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: medicines.length,
                  itemBuilder: (context, index) {
                    return MedicineCard(medicine: medicines[index]);
                  },
                ),
                const SizedBox(height: 16),

                // Verified Community Reviews & Trust Section
                _buildCommunityTrustSection(isArabic),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Verified Community Reviews & Trust Section
  Widget _buildCommunityTrustSection(bool isArabic) {
    final reviews = [
      {
        'name': isArabic ? 'الحاج محمد البسيوني' : 'Haj Mohamed El-Basyouni',
        'location': isArabic
            ? 'قرية بساط كريم الدين (المسجد الكبير)'
            : 'Besat Village (Grand Mosque)',
        'rating': 5,
        'comment': isArabic
            ? 'ما شاء الله دكتورة مها قمة في الذوق والأمانة والدواء وصل لحد بيتنا في قرية بساط بسرعة ومعاملة محترمة جداً.'
            : 'Outstanding care from Dr. Maha. Medicines delivered swiftly to our home in Besat Village with utmost honesty.',
        'tag': isArabic
            ? 'أدوية أصلية وتوصيل معتمد'
            : 'Authentic Meds & Express',
      },
      {
        'name': isArabic ? 'أستاذ أحمد متولي' : 'Prof. Ahmed Metwally',
        'location': isArabic
            ? 'مدرس - قرية بساط كريم الدين'
            : 'Teacher - Besat Karim El-Din Village',
        'rating': 5,
        'comment': isArabic
            ? 'خدمة ممتازة، الروشتة بتتراجع بدقة وأدوية الأنسولين بتوصل لحد بيتنا في بساط في أكياس تبريد محكمة. ربنا يبارك فيكم.'
            : 'Excellent clinical review, cold-chain insulin packaging delivered right to our home in Besat. Great blessing.',
        'tag': isArabic ? 'سلسلة تبريد دوائية معتمدة' : 'Cold Chain Certified',
      },
      {
        'name': isArabic ? 'أم أحمد' : 'Om Ahmed',
        'location': isArabic
            ? 'قرية بساط كريم الدين (الشارع الرئيسي)'
            : 'Besat Karim El-Din (Main St.)',
        'rating': 5,
        'comment': isArabic
            ? 'تطبيق سهل ومريح جداً ودايماً كل الأدوية متوفرة وبتوصل بسرعة واستشارة الدكتورة بتطمن أهالي القرية.'
            : 'Very convenient app. All medications available promptly with reassuring consultations for the village.',
        'tag': isArabic ? 'استشارة صيدلانية معتمدة' : 'Clinical Consultation',
      },
      {
        'name': isArabic ? 'د. إبراهيم خليل' : 'Dr. Ibrahim Khalil',
        'location': isArabic
            ? 'طبيب بشري • قرية بساط كريم الدين'
            : 'Physician • Besat Karim El-Din Village',
        'rating': 5,
        'comment': isArabic
            ? 'فخر لأهالي قرية بساط كريم الدين، دقة صيدلانية سريرية عالية في صرف الوصفات الطبية وأدوية أصلية 100%.'
            : 'Pride of Besat Karim El-Din Village. High clinical standards and 100% authentic medications.',
        'tag': isArabic ? 'ثقة الأطباء والمرضى' : 'Doctor Recommended',
      },
    ];

    return Container(
      margin: const EdgeInsets.only(top: 8, bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Overall Rating 5.0
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFE6F4EA),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFCEEAD6)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.star_rounded,
                        color: Color(0xFFF9AB00), size: 18),
                    SizedBox(width: 4),
                    Text(
                      '5.0',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isArabic
                          ? 'تقييمات وثقة أهالي قرية بساط كريم الدين'
                          : 'Besat Village Community Trust & Reviews',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    Text(
                      isArabic
                          ? 'أكثر من 850 تقييم 5 نجوم معتمد'
                          : 'Over 850 verified 5-star patient reviews',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF0F9D58),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 12),

          // Reviews List
          ...reviews.map((rev) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFEEF2F6)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                          children: [
                            CircleAvatar(
                              radius: 14,
                              backgroundColor:
                                  AppColors.primary.withValues(alpha: 0.1),
                              child: const Icon(Icons.person_rounded,
                                  size: 16, color: AppColors.primary),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  rev['name'] as String,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1E293B),
                                  ),
                                ),
                                Text(
                                  rev['location'] as String,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                              ],
                              ),
                            ),
                          ],
                          ),
                        ),
                        Row(
                          children: List.generate(
                            5,
                            (index) => const Icon(
                              Icons.star_rounded,
                              size: 14,
                              color: Color(0xFFF9AB00),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      rev['comment'] as String,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF334155),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        rev['tag'] as String,
                        style: const TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1B5E20),
                        ),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  // Header Greeting Row
  Widget _buildHeaderGreeting(
    BuildContext context,
    AppState appState,
    bool isArabic,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Branch info
              Row(
                children: [
                  const Icon(
                    Icons.location_on_rounded,
                    size: 15,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      context.tr('branch_name'),
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),

              // Welcoming Greeting
              Text(
                context.tr('greeting'),
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 6),

              // Heartfelt Healing Prayer for all Patients
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.secondaryContainer.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.secondary.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.favorite_rounded,
                      size: 14,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        context.tr('patient_prayer'),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Notifications Bell
        Stack(
          clipBehavior: Clip.none,
          children: [
            Material(
              color: AppColors.surfaceContainerLowest,
              shape: const CircleBorder(),
              elevation: 1,
              shadowColor: AppColors.shadowTint,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () {
                  appState.markNotificationsRead();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isArabic
                            ? 'لا توجد إشعارات جديدة حالياً'
                            : 'No new notifications currently',
                      ),
                    ),
                  );
                },
                child: const SizedBox(
                  width: 44,
                  height: 44,
                  child: Icon(
                    Icons.notifications_none_rounded,
                    color: AppColors.onSurface,
                    size: 22,
                  ),
                ),
              ),
            ),
            if (appState.unreadNotifications > 0)
              PositionedDirectional(
                top: 2,
                end: 2,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      appState.unreadNotifications.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  // Search Bar with Barcode Scanner
  Widget _buildSearchBar(
    BuildContext context,
    CatalogState catalogState,
    AppState appState,
  ) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(14),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0C105B45),
                  blurRadius: 10,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(
                color: Color(0xFF17231E),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
              cursorColor: AppColors.primary,
              onChanged: (query) {
                catalogState.setSearchQuery(query);
              },
              onSubmitted: (query) {
                catalogState.setSearchQuery(query);
                appState.setTab(1); // switch to catalog
              },
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(horizontal: 14),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: AppColors.outline,
                  size: 22,
                ),
                suffixIcon: IconButton(
                  icon: const Icon(
                    Icons.mic_none_rounded,
                    color: AppColors.onSurfaceVariant,
                    size: 20,
                  ),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('البحث الصوتي جاهز')),
                    );
                  },
                ),
                hintText: context.tr('search_placeholder'),
                hintStyle: const TextStyle(
                  fontSize: 13,
                  color: AppColors.outline,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),

        // QR / Barcode Scanner button
        Material(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                      'تم تفعيل الماسح الضوئي لباركود علبة الدواء والروشتة'),
                ),
              );
            },
            child: const SizedBox(
              width: 52,
              height: 52,
              child: Icon(
                Icons.qr_code_scanner_rounded,
                color: AppColors.tertiaryFixed,
                size: 24,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Apothecary Luxury Hero Banner
  Widget _buildHeroBanner(
    BuildContext context,
    bool isArabic,
    AppState appState,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x35004230),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
        gradient: AppColors.heroMeshGradient,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row with Trust Shield Badge & Official Pharmacy Emblem
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.verified_user_rounded,
                      size: 15,
                      color: AppColors.tertiaryFixed,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        context.tr('verified_supervision'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryFixed,
                        ),
                      ),
                    ),
                  ],
                ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.25),
                    width: 1.2,
                  ),
                ),
                child: const PharmacyLogo(
                  size: 44,
                  variant: PharmacyLogoVariant.iconOnly,
                  isDark: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Heading
          Text(
            context.tr('hero_title'),
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.onPrimary,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 6),

          // Body text
          Text(
            context.tr('hero_desc'),
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.primaryFixedDim,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF17181A),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    setState(() {
                      _isQuickOrderOpen = !_isQuickOrderOpen;
                    });
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.medication_rounded,
                        size: 17,
                        color: Color(0xFF17181A),
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          context.tr('order_medication'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        _isQuickOrderOpen
                            ? Icons.expand_less_rounded
                            : Icons.expand_more_rounded,
                        size: 17,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white, width: 1.2),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => appState.setTab(1),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.medical_services_outlined,
                        color: Colors.white,
                        size: 17,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          context.tr('browse_catalog'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Live Pharmacy Order Tracker Card
  Widget _buildActiveOrderLiveCard(
    BuildContext context,
    bool isArabic,
    AppState appState,
    PharmacyOrder activeOrder,
  ) {
    final currentStage = (activeOrder.stages.isNotEmpty &&
            activeOrder.currentStageIndex < activeOrder.stages.length)
        ? activeOrder.stages[activeOrder.currentStageIndex]
        : null;
    final isDelivered =
        activeOrder.currentStageIndex >= activeOrder.stages.length - 1;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x18105B45),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: isDelivered ? AppColors.outlineVariant : const Color(0xFF25D366),
          width: 1.8,
        ),
      ),
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: isDelivered
                          ? AppColors.primary
                          : const Color(0xFF25D366),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${isArabic ? "طلبك الجاري" : "Active Order"} #${activeOrder.orderNumber}',
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onSurface,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.secondaryContainer,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  isDelivered
                      ? (isArabic ? 'تم الاستلام بنجاح' : 'Received')
                      : (currentStage?.localizedTitle(isArabic) ??
                          (isArabic ? 'جارٍ التجهيز' : 'In Progress')),
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Stepper mini progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              height: 5,
              child: Row(
                children: [
                  Expanded(
                    flex: (activeOrder.currentStageIndex + 1)
                        .clamp(1, activeOrder.stages.length),
                    child: Container(color: AppColors.primary),
                  ),
                  Expanded(
                    flex: (activeOrder.stages.length -
                            (activeOrder.currentStageIndex + 1))
                        .clamp(0, activeOrder.stages.length),
                    child: Container(color: AppColors.surfaceContainerHigh),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.schedule_rounded,
                    size: 14,
                    color: AppColors.secondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    isDelivered
                        ? (isArabic
                            ? 'تم التسليم بالسلامة'
                            : 'Delivered safely')
                        : activeOrder.localizedEstimatedArrival(isArabic),
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              InkWell(
                onTap: () => appState.setTab(3),
                child: Row(
                  children: [
                    Text(
                      isArabic ? 'تتبع الطلب بالكامل' : 'Track Order',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 3),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 11,
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
