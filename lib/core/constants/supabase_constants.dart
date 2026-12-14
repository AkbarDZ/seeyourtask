/// Supabase project configuration constants.
/// Replace placeholder values with your actual project credentials from the Supabase dashboard.
class SupabaseConstants {
  const SupabaseConstants._();

  static const String supabaseUrl = 'https://ybrfzsrwvixuvybdnvte.supabase.co';
  static const String supabaseAnonKey = 'sb_publishable_7MHjmBy8HlD5OYJLBkSUTw_YgGre_Nb';

  /// Returns true only if real credentials have been configured.
  static bool get isConfigured =>
      supabaseUrl != 'YOUR_SUPABASE_PROJECT_URL' &&
      supabaseAnonKey != 'YOUR_SUPABASE_ANON_KEY' &&
      supabaseUrl.startsWith('https://');
}
