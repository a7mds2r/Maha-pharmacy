import 'package:flutter/material.dart';

import '../models/medicine.dart';

enum SortOption {
  relevance,
  priceLowToHigh,
  priceHighToLow,
}

class CatalogState extends ChangeNotifier {
  String _searchQuery = '';
  String _selectedCategorySlug = 'all';
  bool _rxOnly = false;
  SortOption _sortOption = SortOption.relevance;

  final List<Medicine> _allMedicines = Medicine.sampleCatalog;

  String get searchQuery => _searchQuery;
  String get selectedCategorySlug => _selectedCategorySlug;
  bool get rxOnly => _rxOnly;
  SortOption get sortOption => _sortOption;

  void setSearchQuery(String query) {
    _searchQuery = query.trim().toLowerCase();
    notifyListeners();
  }

  void setSelectedCategory(String? slug) {
    _selectedCategorySlug = slug ?? 'all';
    notifyListeners();
  }

  void toggleRxOnly(bool value) {
    _rxOnly = value;
    notifyListeners();
  }

  void setSortOption(SortOption option) {
    _sortOption = option;
    notifyListeners();
  }

  List<Medicine> get filteredMedicines {
    List<Medicine> result = _allMedicines.where((med) {
      // Category filter
      if (_selectedCategorySlug != 'all' &&
          med.categorySlug != _selectedCategorySlug) {
        return false;
      }
      // Rx Only filter
      if (_rxOnly && !med.isRxRequired) {
        return false;
      }
      // Search query filter (matches trade name, scientific molecule, or manufacturer in Arabic or English)
      if (_searchQuery.isNotEmpty) {
        final matchesNameAr = med.nameAr.toLowerCase().contains(_searchQuery);
        final matchesNameEn = med.nameEn.toLowerCase().contains(_searchQuery);
        final matchesMoleculeAr =
            med.moleculeAr.toLowerCase().contains(_searchQuery);
        final matchesMoleculeEn =
            med.moleculeEn.toLowerCase().contains(_searchQuery);
        final matchesMfr =
            med.manufacturer.toLowerCase().contains(_searchQuery);
        if (!matchesNameAr &&
            !matchesNameEn &&
            !matchesMoleculeAr &&
            !matchesMoleculeEn &&
            !matchesMfr) {
          return false;
        }
      }
      return true;
    }).toList();

    // Sorting
    switch (_sortOption) {
      case SortOption.priceLowToHigh:
        result.sort((a, b) => a.price.compareTo(b.price));
        break;
      case SortOption.priceHighToLow:
        result.sort((a, b) => b.price.compareTo(a.price));
        break;
      case SortOption.relevance:
        break;
    }

    return result;
  }
}

