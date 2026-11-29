/// Values come from `--dart-define-from-file=env/supabase.json`.
/// The publishable key is public by design; data is protected by Row Level Security.
/// Never put the secret (service_role) key here.
abstract final class SupabaseConfig {
  static const url = String.fromEnvironment('SUPABASE_URL');
  static const publishableKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  static bool get isConfigured => url.isNotEmpty && publishableKey.isNotEmpty;
}
