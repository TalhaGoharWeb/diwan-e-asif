import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/theme.dart';
import '../services/supabase_service.dart';
import 'catalogue.dart';

/// App-wide state: catalogue, favourites, settings. Original code written
/// for this debug build; providers are deliberately simple (ChangeNotifier)
/// so the debug build has no extra state-management dependency.
class AppState extends ChangeNotifier {
  AppState() {
    // A Supabase status change rebuilds Settings (and anything else
    // listening to AppState) without a second notifier to wire up.
    supabase.addListener(notifyListeners);
  }

  /// Connection-only Supabase service (v0.2.1): status + health check.
  /// No tables, no sync, no data traffic.
  final SupabaseService supabase = SupabaseService();

  Catalogue? _catalogue;
  bool _loaded = false;

  final Set<String> _favouriteIds = {};
  final List<String> _favouriteOrder = [];
  final List<String> _recentSearches = [];

  /// Sher font-size step index into [sherFontSteps] (default 2 = 20 sp).
  int fontStep = 2;

  ReaderTheme readerTheme = ReaderTheme.light;
  AppThemeMode appThemeMode = AppThemeMode.light;
  bool textOnlyDefault = false;

  bool get loaded => _loaded;
  Catalogue get catalogue => _catalogue!;

  List<Kalam> get favourites {
    final all = <Kalam>[];
    for (final id in _favouriteOrder.reversed) {
      final k = _catalogue?.byId(id);
      if (k != null && !k.locked) all.add(k);
    }
    return all;
  }

  bool isFavourite(String id) => _favouriteIds.contains(id);

  List<String> get recentSearches => List.unmodifiable(_recentSearches);

  Future<void> init() async {
    // Supabase connects in the background and never blocks the catalogue
    // load: offline, the app starts exactly as before (init never throws).
    unawaited(supabase.init());
    _catalogue = await Catalogue.load();
    final prefs = await SharedPreferences.getInstance();
    _favouriteIds.addAll(prefs.getStringList('favourites') ?? const []);
    _favouriteOrder.addAll(prefs.getStringList('favourite_order') ?? const []);
    _favouriteOrder.retainWhere(_favouriteIds.contains);
    for (final id in _favouriteIds) {
      if (!_favouriteOrder.contains(id)) _favouriteOrder.add(id);
    }
    _recentSearches.addAll(prefs.getStringList('recent_searches') ?? const []);
    fontStep = prefs.getInt('font_step') ?? 2;
    if (fontStep < 0 || fontStep > 4) fontStep = 2;
    readerTheme = ReaderTheme.values[prefs.getInt('reader_theme') ?? 0];
    appThemeMode = AppThemeMode.values[prefs.getInt('app_theme') ?? 0];
    textOnlyDefault = prefs.getBool('text_only_default') ?? false;
    _loaded = true;
    notifyListeners();
  }

  Future<void> _savePrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('favourites', _favouriteIds.toList());
    await prefs.setStringList('favourite_order', _favouriteOrder);
    await prefs.setStringList('recent_searches', _recentSearches);
    await prefs.setInt('font_step', fontStep);
    await prefs.setInt('reader_theme', readerTheme.index);
    await prefs.setInt('app_theme', appThemeMode.index);
    await prefs.setBool('text_only_default', textOnlyDefault);
  }

  Future<void> toggleFavourite(String id) async {
    if (_favouriteIds.contains(id)) {
      _favouriteIds.remove(id);
      _favouriteOrder.remove(id);
    } else {
      _favouriteIds.add(id);
      _favouriteOrder.add(id);
    }
    notifyListeners();
    await _savePrefs();
  }

  Future<void> setFontStep(int step) async {
    fontStep = step.clamp(0, 4);
    notifyListeners();
    await _savePrefs();
  }

  Future<void> setReaderTheme(ReaderTheme theme) async {
    readerTheme = theme;
    notifyListeners();
    await _savePrefs();
  }

  Future<void> setAppThemeMode(AppThemeMode mode) async {
    appThemeMode = mode;
    notifyListeners();
    await _savePrefs();
  }

  Future<void> setTextOnlyDefault(bool value) async {
    textOnlyDefault = value;
    notifyListeners();
    await _savePrefs();
  }

  Future<void> addRecentSearch(String query) async {
    final q = query.trim();
    if (q.isEmpty) return;
    _recentSearches.remove(q);
    _recentSearches.insert(0, q);
    if (_recentSearches.length > 10) {
      _recentSearches.removeRange(10, _recentSearches.length);
    }
    notifyListeners();
    await _savePrefs();
  }

  Future<void> clearRecentSearches() async {
    _recentSearches.clear();
    notifyListeners();
    await _savePrefs();
  }

  Future<void> clearAllLocalData() async {
    _favouriteIds.clear();
    _favouriteOrder.clear();
    _recentSearches.clear();
    fontStep = 2;
    readerTheme = ReaderTheme.light;
    appThemeMode = AppThemeMode.light;
    textOnlyDefault = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    notifyListeners();
  }
}
