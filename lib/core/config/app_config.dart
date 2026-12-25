class AppConfig {
  static const String supabaseUrl = 'https://suqiuhjqpadodbdydjif.supabase.co';
  static const String supabasePublishableKey =
      'sb_publishable_aPjxrSpeqQl-ygFQu6q4-Q_-sgXp_v8';

  static bool get supabaseEnabled => supabaseUrl.startsWith('https://');
  static const String appName = 'FITNESS TRACKER';
}
