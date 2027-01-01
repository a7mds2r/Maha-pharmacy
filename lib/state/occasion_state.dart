import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/occasion/occasion_config.dart';
import '../models/occasion.dart';

/// Holds the occasion that is live today, if any.
///
/// It never throws and never blocks the first frame: the app starts with no
/// occasion, asks the table quietly in the background, and shows a banner only
/// if an answer arrives and a row is live today.
class OccasionState extends ChangeNotifier {
  OccasionState({DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;

  static const Duration _timeout = Duration(seconds: 5);
  static const String _dismissedKey = 'occasion_banner_dismissed';
  static const String _greetedKey = 'occasion_greeted';

  Occasion? _live;
  String? _dismissedId;
  String? _greetedId;
  bool _loaded = false;

  Occasion? get live => _live;
  bool get loaded => _loaded;

  bool get showBanner =>
      _live != null && _dismissedId != _live!.id;

  /// The greeting is shown once per occasion, on the first open in its window.
  bool get showGreeting =>
      _live != null && _greetedId != _live!.id;

  /// Test hook: pretend an occasion is live without touching the network.
  @visibleForTesting
  void debugSetLive(Occasion? occasion) {
    _live = occasion;
    _loaded = true;
    notifyListeners();
  }

  Future<void> load() async {
    _live = _pickLocal() ?? await _pickRemote() ?? _pickLocal();
    _loaded = true;
    notifyListeners();
    await _restoreDismissals();
  }

  Occasion? _pickLocal() {
    for (final occasion in OccasionConfig.local) {
      if (occasion.isLiveAt(_clock())) return occasion;
    }
    return null;
  }

  Future<Occasion?> _pickRemote() async {
    try {
      final client = Supabase.instance.client;
      final today = _clock();
      final iso = today.toIso8601String().split('T').first;
      final rows = await client
          .from(OccasionConfig.table)
          .select()
          .lte('starts_on', iso)
          .gte('ends_on', iso)
          .eq('is_active', true)
          .limit(5)
          .timeout(_timeout);
      for (final row in rows) {
        final occasion = Occasion.tryFromJson(row as Map<String, dynamic>);
        if (occasion != null && occasion.isLiveAt(today)) return occasion;
      }
      return null;
    } catch (error) {
      // No table, no network, no permission: the app behaves as if there were
      // no occasion at all.
      debugPrint('Occasion lookup skipped: $error');
      return null;
    }
  }

  Future<void> _restoreDismissals() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _dismissedId = prefs.getString(_dismissedKey);
      _greetedId = prefs.getString(_greetedKey);
      notifyListeners();
    } catch (_) {
      // Without storage the banner is simply dismissible for this session.
    }
  }

  Future<void> dismissBanner() async {
    final id = _live?.id;
    if (id == null) return;
    _dismissedId = id;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_dismissedKey, id);
    } catch (_) {}
  }

  Future<void> markGreetingShown() async {
    final id = _live?.id;
    if (id == null) return;
    _greetedId = id;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_greetedKey, id);
    } catch (_) {}
  }
}
