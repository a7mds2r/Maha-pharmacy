import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../models/category.dart';
import '../../state/app_state.dart';
import '../../state/catalog_state.dart';
import '../../widgets/medicine_card.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showSortSheet(BuildContext context, CatalogState catalogState) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      backgroundColor: AppColors.surfaceContainerLowest,
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr('sort_relevance'),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(context.tr('sort_relevance')),
                trailing: catalogState.sortOption == SortOption.relevance
                    ? const Icon(Icons.check, color: AppColors.primary)
                    : null,
                onTap: () {
                  catalogState.setSortOption(SortOption.relevance);
                  Navigator.pop(ctx);
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(context.tr('sort_price_low')),
                trailing: catalogState.sortOption == SortOption.priceLowToHigh
                    ? const Icon(Icons.check, color: AppColors.primary)
                    : null,
                onTap: () {
                  catalogState.setSortOption(SortOption.priceLowToHigh);
                  Navigator.pop(ctx);
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(context.tr('sort_price_high')),
                trailing: catalogState.sortOption == SortOption.priceHighToLow
                    ? const Icon(Icons.check, color: AppColors.primary)
                    : null,
                onTap: () {
                  catalogState.setSortOption(SortOption.priceHighToLow);
                  Navigator.pop(ctx);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final catalogState = context.watch<CatalogState>();
    final isArabic = appState.isArabic;
    final categories = CategoryItem.sampleCategories;
    final medicines = catalogState.filteredMedicines;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Search & Category Row Section
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              color: AppColors.surface,
              child: Column(
                children: [
                  // Search Box
                  Container(
                    height: 50,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x0A105B45),
                          blurRadius: 8,
                          offset: Offset(0, 2),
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
                      onChanged: (val) => catalogState.setSearchQuery(val),
                      decoration: InputDecoration(
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 14),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: AppColors.primary,
                          size: 22,
                        ),
                        suffixIcon: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_searchController.text.isNotEmpty)
                              IconButton(
                                icon: const Icon(
                                  Icons.clear_rounded,
                                  size: 18,
                                  color: AppColors.outline,
                                ),
                                onPressed: () {
                                  _searchController.clear();
                                  catalogState.setSearchQuery('');
                                },
                              ),
                            IconButton(
                              icon: const Icon(
                                Icons.qr_code_scanner_rounded,
                                color: AppColors.primary,
                                size: 20,
                              ),
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('ماسح الباركود نشط'),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                        hintText: context.tr('search_catalog_hint'),
                        hintStyle: const TextStyle(
                          fontSize: 12,
                          color: AppColors.outline,
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Horizontal Category Pills
                  SizedBox(
                    height: 38,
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
                            size: 15,
                            color: isSelected
                                ? AppColors.onPrimary
                                : AppColors.primary,
                          ),
                          label: Text(
                            cat.localizedName(isArabic),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? AppColors.onPrimary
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
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            // Filter & Utility Strip
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      // Sort button
                      InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => _showSortSheet(context, catalogState),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainer,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.swap_vert_rounded,
                                size: 16,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                context.tr('sort_relevance'),
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),

                      // Filter icon
                      InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => _showSortSheet(context, catalogState),
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainer,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.tune_rounded,
                            size: 16,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Rx Only Switch
                  Row(
                    children: [
                      Text(
                        context.tr('rx_only'),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Switch(
                        value: catalogState.rxOnly,
                        onChanged: (val) => catalogState.toggleRxOnly(val),
                        activeThumbColor: AppColors.primary,
                        activeTrackColor: AppColors.secondaryContainer,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Clinical Assurance Micro-Banner
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.outlineVariant.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 26,
                      height: 26,
                      decoration: const BoxDecoration(
                        color: AppColors.secondaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.verified_user_rounded,
                          size: 15,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.tr('clinical_banner_title'),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            context.tr('clinical_banner_desc'),
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppColors.onSurfaceVariant,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Product Grid
            Expanded(
              child: medicines.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.search_off_rounded,
                            size: 64,
                            color: AppColors.outline,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            isArabic
                                ? 'لم يتم العثور على أدوية مطابقة'
                                : 'No matching medicines found',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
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
            ),
          ],
        ),
      ),
    );
  }
}

