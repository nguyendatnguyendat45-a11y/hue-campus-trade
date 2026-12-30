import 'package:flutter_dotenv/flutter_dotenv.dart';

class SupabaseConstants {
  static String _requireEnv(String key) {
    final value = dotenv.env[key]?.trim();

    if (value == null || value.isEmpty) {
      throw StateError(
        'THIẾU CẤU HÌNH BIẾN MÔI TRƯỜNG: $key\n'
        'Vui lòng cấu hình $key trong file .env (khi chạy local) hoặc trong phần Environment Variables của Vercel Dashboard (khi deploy Web).',
      );
    }
    return value;
  }

  static String get supabaseUrl {
    final val = dotenv.env['SUPABASE_URL']?.trim();
    if (val != null && val.isNotEmpty) return val;
    return _requireEnv('SUPABASE_URL');
  }

  static String get publishableKey {
    // Hỗ trợ linh hoạt cả SUPABASE_PUBLISHABLE_KEY hoặc SUPABASE_ANON_KEY từ biến môi trường
    final key = (dotenv.env['SUPABASE_PUBLISHABLE_KEY'] ??
            dotenv.env['SUPABASE_ANON_KEY'])
        ?.trim();
    if (key != null && key.isNotEmpty) return key;

    throw StateError(
      'THIẾU CẤU HÌNH: SUPABASE_PUBLISHABLE_KEY hoặc SUPABASE_ANON_KEY\n'
      'Vui lòng cấu hình biến môi trường SUPABASE_PUBLISHABLE_KEY trong file .env (local) hoặc Vercel Dashboard (Production).',
    );
  }
}
