import 'package:flutter/material.dart';

class AppState extends ChangeNotifier {
  Locale _locale = const Locale('ar');
  ThemeMode _themeMode = ThemeMode.system; // Defaults to phone's system dark/light mode
  int _currentTabIndex = 0;
  int _unreadNotifications = 0;
  final String _userNameAr = 'عزيزنا المريض';
  final String _userNameEn = 'Valued Patient';
  final bool _isVip = true;

  bool _hasCompletedOnboarding = true;
  bool _isAdminMode = false;
  bool _highContrast = false;
  double _fontScale = 1.0;
  bool _notificationsEnabled = true;

  Locale get locale => _locale;
  ThemeMode get themeMode => _themeMode;
  bool get isArabic => _locale.languageCode == 'ar';
  int get currentTabIndex => _currentTabIndex;
  int get unreadNotifications => _unreadNotifications;
  String get userName => isArabic ? _userNameAr : _userNameEn;
  bool get isVip => _isVip;

  bool get hasCompletedOnboarding => _hasCompletedOnboarding;
  bool get isAdminMode => _isAdminMode;
  bool get highContrast => _highContrast;
  double get fontScale => _fontScale;
  bool get notificationsEnabled => _notificationsEnabled;

  void toggleLanguage() {
    if (_locale.languageCode == 'ar') {
      _locale = const Locale('en');
    } else {
      _locale = const Locale('ar');
    }
    notifyListeners();
  }

  void setLocale(Locale newLocale) {
    if (_locale != newLocale) {
      _locale = newLocale;
      notifyListeners();
    }
  }

  void setTab(int index) {
    final clamped = index.clamp(0, 3);
    if (_currentTabIndex != clamped) {
      _currentTabIndex = clamped;
      notifyListeners();
    }
  }

  void markNotificationsRead() {
    _unreadNotifications = 0;
    notifyListeners();
  }

  void setOnboardingCompleted(bool completed) {
    _hasCompletedOnboarding = completed;
    notifyListeners();
  }

  void setAdminMode(bool isAdmin) {
    _isAdminMode = isAdmin;
    notifyListeners();
  }

  void toggleHighContrast() {
    _highContrast = !_highContrast;
    notifyListeners();
  }

  void setFontScale(double scale) {
    _fontScale = scale;
    notifyListeners();
  }

  void toggleNotifications() {
    _notificationsEnabled = !_notificationsEnabled;
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode != mode) {
      _themeMode = mode;
      notifyListeners();
    }
  }

  void cycleThemeMode() {
    if (_themeMode == ThemeMode.system) {
      _themeMode = ThemeMode.dark;
    } else if (_themeMode == ThemeMode.dark) {
      _themeMode = ThemeMode.light;
    } else {
      _themeMode = ThemeMode.system;
    }
    notifyListeners();
  }
}

