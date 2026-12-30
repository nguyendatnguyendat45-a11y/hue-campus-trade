import 'package:flutter_dotenv/flutter_dotenv.dart';

class SupabaseConstants {
  static const String _defaultSupabaseUrl =
      'https://rgcudcubyyzqhyikmyga.supabase.co';
  static const String _defaultPublishableKey =
      'sb_publishable_WnscL5T9HyCoNJ4EqmnypQ_LW3bSCl1';

  static String get supabaseUrl {
    final val = dotenv.env['SUPABASE_URL']?.trim();
    if (val != null && val.isNotEmpty) return val;
    return _defaultSupabaseUrl;
  }

  static String get publishableKey {
    // Hỗ trợ linh hoạt cả SUPABASE_PUBLISHABLE_KEY hoặc SUPABASE_ANON_KEY từ biến môi trường
    final key = (dotenv.env['SUPABASE_PUBLISHABLE_KEY'] ??
            dotenv.env['SUPABASE_ANON_KEY'])
        ?.trim();
    if (key != null && key.isNotEmpty) return key;
    return _defaultPublishableKey;
  }
}
