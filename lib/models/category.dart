import 'package:flutter/material.dart';

class CategoryItem {
  final String id;
  final String slug;
  final String nameAr;
  final String nameEn;
  final IconData icon;

  const CategoryItem({
    required this.id,
    required this.slug,
    required this.nameAr,
    required this.nameEn,
    required this.icon,
  });

  String localizedName(bool isArabic) => isArabic ? nameAr : nameEn;

  static List<CategoryItem> get sampleCategories => [
        const CategoryItem(
          id: 'cat-all',
          slug: 'all',
          nameAr: 'الكل',
          nameEn: 'All',
          icon: Icons.grid_view_rounded,
        ),
        const CategoryItem(
          id: 'cat-chronic',
          slug: 'chronic',
          nameAr: 'أدوية مزمنة',
          nameEn: 'Chronic Care',
          icon: Icons.medication_rounded,
        ),
        const CategoryItem(
          id: 'cat-pain',
          slug: 'pain',
          nameAr: 'مسكنات الألم',
          nameEn: 'Pain Relief',
          icon: Icons.healing_rounded,
        ),
        const CategoryItem(
          id: 'cat-mom-baby',
          slug: 'mom-baby',
          nameAr: 'الأمومة والطفل',
          nameEn: 'Baby & Mom',
          icon: Icons.child_care_rounded,
        ),
        const CategoryItem(
          id: 'cat-derma',
          slug: 'derma',
          nameAr: 'صحة البشرة',
          nameEn: 'Skin Health',
          icon: Icons.clean_hands_rounded,
        ),
        const CategoryItem(
          id: 'cat-devices',
          slug: 'devices',
          nameAr: 'أجهزة طبية',
          nameEn: 'Medical Devices',
          icon: Icons.monitor_heart_rounded,
        ),
        const CategoryItem(
          id: 'cat-vitamins',
          slug: 'vitamins',
          nameAr: 'فيتامينات ومكملات',
          nameEn: 'Vitamins & Immunity',
          icon: Icons.eco_rounded,
        ),
      ];
}

