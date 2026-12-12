/// Build-time values given with `--dart-define` (see run.ps1).
/// Never put a service-role key here.
abstract final class Env {
  static const backend = String.fromEnvironment(
    'BACKEND',
    defaultValue: 'memory',
  );
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );
}
