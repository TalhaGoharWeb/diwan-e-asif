/// Supabase connection config (connection-only, v0.2.1).
///
/// The publishable (anon) key is public by design: Supabase security comes
/// from Row Level Security, not from hiding this key. It is safe to embed
/// in the app and in this repository.
///
/// The secret / service_role key must NEVER appear in this app, in any
/// file, in any test, or in any log. It lives only in secure storage and
/// is used for admin work outside the app.
///
/// No other file under lib/ may contain the key string below: see
/// test/supabase_config_test.dart, which enforces that.
class SupabaseConfig {
  /// Diwan-e-Asif Supabase project.
  static const String url = 'https://mwwunkplseukvnwnnchr.supabase.co';

  /// Publishable (anon public) key for the project above.
  static const String publishableKey =
      'sb_publishable_UE6WRFzWhC_imNVvRnVtGQ_yqwBxi0v';

  /// True when both values are present. The app treats a missing config
  /// as "Not configured" and works fully offline.
  static bool get isConfigured =>
      url.isNotEmpty && publishableKey.isNotEmpty;
}
