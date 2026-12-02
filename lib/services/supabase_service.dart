import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/supabase_config.dart';

/// Connection status shown in Settings.
enum SupabaseStatus {
  /// No URL/key configured in [SupabaseConfig].
  notConfigured,

  /// The health check succeeded.
  connected,

  /// Unreachable, or the health check failed. The app keeps working
  /// fully offline from its bundled catalogue; tap the Settings row
  /// to re-check.
  offline,
}

/// Connection-only Supabase wiring (v0.2.1). No tables, no sync, no data
/// reads or writes: the only network call is GET /auth/v1/health.
///
/// [init] never throws: any failure (no network, timeout, bad config)
/// leaves the status as [SupabaseStatus.offline] and the app starts
/// exactly as before, fully offline.
class SupabaseService extends ChangeNotifier {
  /// Creates the service. [healthProbe] is a test seam: when given, it
  /// replaces the real health HTTP call (used to simulate a network
  /// failure in tests). It must return true when the backend is healthy.
  SupabaseService({Future<bool> Function()? healthProbe})
      : _healthProbe = healthProbe ?? _defaultHealthProbe;

  final Future<bool> Function() _healthProbe;

  SupabaseStatus _status = SupabaseConfig.isConfigured
      ? SupabaseStatus.offline
      : SupabaseStatus.notConfigured;
  SupabaseStatus get status => _status;

  /// True once [init] has run (successfully or not).
  bool _initialised = false;
  bool get initialised => _initialised;

  static Future<bool> _defaultHealthProbe() async {
    final response = await http
        .get(
          Uri.parse('${SupabaseConfig.url}/auth/v1/health'),
          headers: {'apikey': SupabaseConfig.publishableKey},
        )
        .timeout(const Duration(seconds: 5));
    return response.statusCode == 200;
  }

  /// Initialises the Supabase client (8 s cap) and runs one health check.
  /// Never throws.
  Future<void> init() async {
    if (!SupabaseConfig.isConfigured) {
      _setStatus(SupabaseStatus.notConfigured);
      _initialised = true;
      return;
    }
    try {
      await Supabase.initialize(
        url: SupabaseConfig.url,
        publishableKey: SupabaseConfig.publishableKey,
      ).timeout(const Duration(seconds: 8));
      await checkHealth();
    } catch (_) {
      // Includes timeouts, no network, and "already initialised" on a
      // second init in the same process (tests): the app is offline either
      // way and must keep working from its bundled catalogue.
      _setStatus(SupabaseStatus.offline);
    } finally {
      _initialised = true;
    }
  }

  /// Re-runs the health check (5 s cap) and updates the status.
  /// Never throws. Returns the new status.
  Future<SupabaseStatus> checkHealth() async {
    if (!SupabaseConfig.isConfigured) {
      _setStatus(SupabaseStatus.notConfigured);
      return _status;
    }
    try {
      final healthy = await _healthProbe();
      _setStatus(
        healthy ? SupabaseStatus.connected : SupabaseStatus.offline,
      );
    } catch (_) {
      _setStatus(SupabaseStatus.offline);
    }
    return _status;
  }

  void _setStatus(SupabaseStatus value) {
    if (_status == value) return;
    _status = value;
    notifyListeners();
  }
}
