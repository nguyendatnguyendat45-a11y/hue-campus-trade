import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/error_formatter.dart';
import '../controllers/auth_controller.dart';
import 'forgot_password_screen.dart';
import '../../info/views/terms_of_service_screen.dart';
import '../../info/views/user_guide_screen.dart';
import 'register_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  // Dùng chung bảng màu studio đen & đỏ Canon của CameraHub (app_colors.dart)
  static const _accent = AppColorsDark.primary;
  static const _accentText = AppColorsDark.price;
  static const _textPrimary = AppColorsDark.textPrimary;
  static const _textSecondary = AppColorsDark.textSecondary;
  static const _textMuted = AppColorsDark.textMuted;

  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      await ref
          .read(authControllerProvider)
          .signIn(
            identifier: _identifierController.text,
            password: _passwordController.text,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đăng nhập thành công!'),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(ErrorFormatter.format(e)),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  InputDecoration _field(String label, IconData icon, {Widget? suffix}) {
    OutlineInputBorder border(Color color, {double width = 1}) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: color, width: width),
        );
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: _textSecondary),
      floatingLabelStyle: const TextStyle(color: _accentText),
      prefixIcon: Icon(icon, color: _textSecondary, size: 20),
      suffixIcon: suffix,
      filled: true,
      fillColor: AppColorsDark.searchFill.withValues(alpha: 0.72),
      enabledBorder: border(AppColorsDark.border),
      focusedBorder: border(_accent, width: 1.5),
      errorBorder: border(AppColorsDark.error),
      focusedErrorBorder: border(AppColorsDark.error, width: 1.5),
      errorStyle: const TextStyle(color: AppColorsDark.primaryDark),
    );
  }

  void _open(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    const inputTextStyle = TextStyle(color: _textPrimary);
    return Scaffold(
      backgroundColor: AppColorsDark.background,
      body: Stack(
        children: [
          // Ảnh cửa hàng làm nền, hơi nhòe để form nổi lên.
          Positioned.fill(
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(
                sigmaX: 3,
                sigmaY: 3,
                tileMode: TileMode.clamp,
              ),
              child: const Image(
                image: AssetImage('assets/images/camerahub_welcome.jpg'),
                fit: BoxFit.cover,
                excludeFromSemantics: true,
              ),
            ),
          ),
          // Lớp phủ studio đen pha đỏ thẫm đồng bộ với banner trang chủ.
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xB80B0B0E),
                    Color(0x99280606),
                    Color(0xCC0B0B0E),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                      child: Container(
                        padding: const EdgeInsets.all(28),
                        decoration: BoxDecoration(
                          color: AppColorsDark.surface.withValues(alpha: 0.80),
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(color: AppColorsDark.border),
                        ),
                        child: _buildForm(inputTextStyle),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (Navigator.canPop(context))
            const SafeArea(child: BackButton(color: _textPrimary)),
        ],
      ),
    );
  }

  Widget _buildForm(TextStyle inputTextStyle) {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: const Image(
                image: AssetImage('assets/images/camerahub_logo.jpg'),
                height: 110,
                fit: BoxFit.contain,
                semanticLabel: 'CameraHub',
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Chào mừng đến CameraHub',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _textPrimary,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Đăng nhập để mua bán máy ảnh, ống kính',
            textAlign: TextAlign.center,
            style: TextStyle(color: _textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _identifierController,
            style: inputTextStyle,
            cursorColor: _accent,
            decoration: _field('Email đăng ký', Icons.person_outline),
            validator: (val) => val == null || val.trim().isEmpty
                ? 'Vui lòng nhập email đăng ký'
                : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            style: inputTextStyle,
            cursorColor: _accent,
            onFieldSubmitted: (_) {
              if (!_isLoading) _handleLogin();
            },
            decoration: _field(
              'Mật khẩu',
              Icons.lock_outline,
              suffix: IconButton(
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: _textSecondary,
                  size: 20,
                ),
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
              ),
            ),
            validator: (val) {
              if (val == null || val.isEmpty) return 'Vui lòng nhập mật khẩu';
              if (val.length < 6) return 'Mật khẩu phải từ 6 ký tự trở lên';
              return null;
            },
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => _open(const ForgotPasswordScreen()),
              style: TextButton.styleFrom(foregroundColor: _accentText),
              child: const Text('Quên mật khẩu?'),
            ),
          ),
          const SizedBox(height: 8),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [AppColors.primary, AppColors.primaryDark],
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: FilledButton(
              onPressed: _isLoading ? null : _handleLogin,
              style: FilledButton.styleFrom(
                backgroundColor: Colors.transparent,
                disabledBackgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(50),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Đăng nhập'),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text(
                'Chưa có tài khoản?',
                style: TextStyle(color: _textSecondary),
              ),
              TextButton(
                onPressed: () => _open(const RegisterScreen()),
                style: TextButton.styleFrom(foregroundColor: _accentText),
                child: const Text('Tạo tài khoản'),
              ),
            ],
          ),
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              TextButton(
                onPressed: () => _open(const UserGuideScreen()),
                style: TextButton.styleFrom(foregroundColor: _textMuted),
                child: const Text('Hướng dẫn sử dụng'),
              ),
              TextButton(
                onPressed: () => _open(const TermsOfServiceScreen()),
                style: TextButton.styleFrom(foregroundColor: _textMuted),
                child: const Text('Điều khoản sử dụng'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
