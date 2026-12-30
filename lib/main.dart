import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/constants/supabase_constants.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'features/auth/views/auth_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await dotenv.load(fileName: '.env');
  } catch (e) {
    debugPrint('Không thể tải .env, chuyển sang cấu hình mặc định: $e');
  }

  await Supabase.initialize(
    url: SupabaseConstants.supabaseUrl,
    publishableKey: SupabaseConstants.publishableKey,
  );

  runApp(const ProviderScope(child: CampusTradeApp()));
}

class CampusTradeApp extends ConsumerWidget {
  const CampusTradeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: 'CameraHub',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      builder: (context, child) =>
          child == null ? const SizedBox.shrink() : _PhoneFrame(child: child),
      home: const AuthGate(),
    );
  }
}

/// Khi mở trên máy tính/trình duyệt rộng, hiển thị ứng dụng trong một khung
/// điện thoại ở giữa màn hình để có cảm giác như app di động thật.
/// Trên điện thoại thật (màn hình hẹp) thì không thay đổi gì.
class _PhoneFrame extends StatelessWidget {
  final Widget child;

  const _PhoneFrame({required this.child});

  static const double _phoneWidth = 414;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    if (mq.size.width < 700) return child;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final frameHeight = (mq.size.height - 40).clamp(560.0, 900.0).toDouble();
    const bezel = 8.0;
    final innerSize = Size(_phoneWidth - bezel * 2, frameHeight - bezel * 2);

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [Color(0xFF0B0B0E), Color(0xFF1C1C22)]
              : const [Color(0xFFF3F4F6), Color(0xFFE5E7EB)],
        ),
      ),
      child: Center(
        child: Container(
          width: _phoneWidth,
          height: frameHeight,
          decoration: BoxDecoration(
            color: const Color(0xFF111111),
            borderRadius: BorderRadius.circular(44),
            boxShadow: const [
              BoxShadow(
                color: Color(0x66000000),
                blurRadius: 48,
                offset: Offset(0, 20),
              ),
            ],
          ),
          padding: const EdgeInsets.all(bezel),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(36),
            child: MediaQuery(
              data: mq.copyWith(size: innerSize),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
