import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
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
      backgroundColor: AppColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppTheme.radiusSheet)),
      ),
      builder: (ctx) {
        final isArabic = context.read<AppState>().isArabic;
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isArabic ? 'ترتيب النتائج' : 'Sort by',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 10),
              _SortTile(
                label: isArabic ? 'الأكثر ملاءمة' : 'Relevance',
                selected: catalogState.sortOption == SortOption.relevance,
                onTap: () {
                  catalogState.setSortOption(SortOption.relevance);
                  Navigator.pop(ctx);
                },
              ),
              _SortTile(
                label: isArabic ? 'الأرخص أولاً' : 'Price: low to high',
                selected: catalogState.sortOption == SortOption.priceLowToHigh,
                onTap: () {
                  catalogState.setSortOption(SortOption.priceLowToHigh);
                  Navigator.pop(ctx);
                },
              ),
              _SortTile(
                label: isArabic ? 'الأغلى أولاً' : 'Price: high to low',
                selected: catalogState.sortOption == SortOption.priceHighToLow,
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
      body: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SearchField(
                    controller: _searchController,
                    isArabic: isArabic,
                    onChanged: catalogState.setSearchQuery,
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 34,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: categories.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final cat = categories[index];
                        final selected =
                            catalogState.selectedCategorySlug == cat.slug;
                        return _Chip(
                          label: cat.localizedName(isArabic),
                          selected: selected,
                          onTap: () =>
                              catalogState.setSelectedCategory(cat.slug),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _FilterButton(
                        icon: Icons.swap_vert_rounded,
                        label: _sortLabel(catalogState.sortOption, isArabic),
                        onTap: () => _showSortSheet(context, catalogState),
                      ),
                      const SizedBox(width: 8),
                      _FilterButton(
                        icon: Icons.verified_outlined,
                        label: isArabic ? 'بوصفة فقط' : 'Rx only',
                        active: catalogState.rxOnly,
                        onTap: () => catalogState.toggleRxOnly(!catalogState.rxOnly),
                      ),
                      const Spacer(),
                      Text(
                        isArabic
                            ? '${medicines.length} صنف'
                            : '${medicines.length} items',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                ],
              ),
            ),
          ),
          if (medicines.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 60),
                child: Column(
                  children: [
                    Icon(
                      Icons.search_off_rounded,
                      size: 28,
                      color: AppColors.onSurfaceVariant.withValues(alpha: 0.6),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      isArabic ? 'لا يوجد دواء بهذا الاسم' : 'No medicine found',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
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
          const SliverToBoxAdapter(child: SizedBox(height: 110)),
        ],
      ),
    );
  }

  String _sortLabel(SortOption option, bool isArabic) {
    switch (option) {
      case SortOption.priceLowToHigh:
        return isArabic ? 'الأرخص' : 'Lowest';
      case SortOption.priceHighToLow:
        return isArabic ? 'الأغلى' : 'Highest';
      case SortOption.relevance:
        return isArabic ? 'الترتيب' : 'Sort';
    }
  }
}

class _SearchField extends StatelessWidget {
  final TextEditingController controller;
  final bool isArabic;
  final ValueChanged<String> onChanged;

  const _SearchField({
    required this.controller,
    required this.isArabic,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppTheme.radiusChip),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Row(
        children: [
          const SizedBox(width: 14),
          const Icon(Icons.search_rounded,
              size: 18, color: AppColors.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              textAlignVertical: TextAlignVertical.center,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.onSurface,
              ),
              cursorColor: AppColors.onSurface,
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: isArabic
                    ? 'ابحث بالاسم التجاري أو العلمي'
                    : 'Search by trade or generic name',
                hintStyle: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _Chip({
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
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: selected ? AppColors.background : AppColors.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _FilterButton({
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
        borderRadius: BorderRadius.circular(AppTheme.radiusPill),
        side: BorderSide(
          color: active
              ? AppColors.onSurface.withValues(alpha: 0.2)
              : AppColors.hairline,
        ),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(width: 5),
              Icon(icon, size: 14, color: AppColors.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _SortTile extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SortTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                color: selected ? AppColors.onSurface : AppColors.onSurfaceVariant,
              ),
            ),
            const Spacer(),
            if (selected)
              const Icon(Icons.check_rounded, size: 16, color: AppColors.accent),
          ],
        ),
      ),
    );
  }
}
