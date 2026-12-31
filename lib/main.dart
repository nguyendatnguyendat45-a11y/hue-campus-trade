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

  ErrorWidget.builder = (FlutterErrorDetails details) {
    return Material(
      color: Colors.white,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: SingleChildScrollView(
              child: Text(
                'Lỗi hiển thị giao diện:\n${details.exceptionAsString()}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red, fontSize: 13),
              ),
            ),
          ),
        ),
      ),
    );
  };

  runApp(const ProviderScope(child: _BootstrapApp()));
}

class _BootstrapApp extends StatefulWidget {
  const _BootstrapApp();

  @override
  State<_BootstrapApp> createState() => _BootstrapAppState();
}

class _BootstrapAppState extends State<_BootstrapApp> {
  bool _ready = false;
  String? _initError;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    setState(() {
      _ready = false;
      _initError = null;
    });

    try {
      await dotenv.load(fileName: '.env');
    } catch (e) {
      debugPrint('Không thể tải .env, chuyển sang cấu hình mặc định: $e');
    }

    String? error;
    try {
      await Supabase.initialize(
        url: SupabaseConstants.supabaseUrl,
        publishableKey: SupabaseConstants.publishableKey,
      ).timeout(const Duration(seconds: 12));
    } catch (e) {
      error = e.toString();
      debugPrint('Lỗi khởi tạo Supabase: $e');
    }

    if (!mounted) return;
    setState(() {
      _ready = true;
      _initError = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          backgroundColor: Color(0xFF0E0E11),
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(
                  color: Color(0xFFCC0000),
                  strokeWidth: 2.5,
                ),
                SizedBox(height: 16),
                Text(
                  'Đang khởi tạo CameraHub...',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_initError != null) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Không thể khởi tạo ứng dụng:\n$_initError',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _init,
                      child: const Text('Thử lại'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return const CampusTradeApp();
  }
}

class CampusTradeApp extends ConsumerWidget {
  final String? initError;

  const CampusTradeApp({super.key, this.initError});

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
      home: initError != null
          ? Scaffold(
              body: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Text(
                      'Không thể khởi tạo ứng dụng:\n$initError',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            )
          : const AuthGate(),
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
