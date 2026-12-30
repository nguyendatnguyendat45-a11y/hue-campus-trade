import 'package:flutter_dotenv/flutter_dotenv.dart';

class SupabaseConstants {
  static const String _defaultSupabaseUrl =
      'https://rgcudcubyyzqhyikmyga.supabase.co';
  static const String _defaultPublishableKey =
      'sb_publishable_WnscL5T9HyCoNJ4EqmnypQ_LW3bSCl1';

  static String? _readEnv(String key) {
    if (!dotenv.isInitialized) return null;
    final val = dotenv.env[key]?.trim();
    return (val != null && val.isNotEmpty) ? val : null;
  }

  static String get supabaseUrl =>
      _readEnv('SUPABASE_URL') ?? _defaultSupabaseUrl;

  static String get publishableKey =>
      _readEnv('SUPABASE_PUBLISHABLE_KEY') ??
      _readEnv('SUPABASE_ANON_KEY') ??
      _defaultPublishableKey;
}
