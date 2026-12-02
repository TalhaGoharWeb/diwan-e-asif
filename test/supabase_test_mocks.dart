import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Mocks the platform channels supabase_flutter touches, so
/// Supabase.initialize can run in tests (no real plugins exist there).
/// Call once per test file, before any SupabaseService.init() runs.
///
/// Channels mocked:
/// - SharedPreferences (Supabase auth storage).
/// - `com.llfbandit.app_links/events` (the deep-link stream
///   supabase_flutter subscribes to on init; without this the test
///   fails with a MissingPluginException from the services library).
void mockSupabasePlatformChannels() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});
  TestWidgetsFlutterBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
    const MethodChannel('com.llfbandit.app_links/events'),
    (MethodCall call) async => null,
  );
}
