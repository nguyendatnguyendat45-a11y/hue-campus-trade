import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../admin/views/admin_portal_screen.dart';
import '../../home/views/home_screen.dart';
import '../controllers/auth_controller.dart';
import 'welcome_screen.dart';

class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return authState.when(
      data: (data) {
        final session = data.session;
        if (session != null) {
          final profileAsync = ref.watch(currentProfileProvider);
          final profile = profileAsync.hasError ? null : profileAsync.value;
          final isMatchingProfile =
              profile != null && profile.id == session.user.id;

          if (isMatchingProfile) {
            if (profile.isBanned) {
              return _BannedAccountScreen(
                reason: profile.bannedReason,
                onSignOut: () => ref.read(authControllerProvider).signOut(),
              );
            }
            if (profile.isAdmin) {
              return const AdminPortalScreen();
            }
            return const HomeScreen();
          }

          if (profileAsync.isLoading) {
            return Scaffold(
              body: Center(
                child: CircularProgressIndicator(
                  color: AppColors.primaryOf(context),
                  strokeWidth: 2.5,
                ),
              ),
            );
          }

          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Không thể tải hồ sơ. Vui lòng thử lại.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => ref.invalidate(currentProfileProvider),
                      child: const Text('Thử lại'),
                    ),
                    TextButton(
                      onPressed: () =>
                          ref.read(authControllerProvider).signOut(),
                      child: const Text('Đăng xuất'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        return const WelcomeScreen();
      },
      loading: () => Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            color: AppColors.primaryOf(context),
            strokeWidth: 2.5,
          ),
        ),
      ),
      error: (e, st) => const WelcomeScreen(),
    );
  }
}

class _BannedAccountScreen extends StatelessWidget {
  final String? reason;
  final VoidCallback onSignOut;

  const _BannedAccountScreen({
    this.reason,
    required this.onSignOut,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.surfaceOf(context),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.errorBgOf(context), width: 1.5),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.errorBgOf(context),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.block,
                        color: AppColors.errorOf(context),
                        size: 40,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Tài khoản đã bị khóa',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimaryOf(context),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Lý do: ${reason != null && reason!.isNotEmpty ? reason : "Vi phạm quy chế giao dịch Đại học Huế"}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13.5,
                        color: AppColors.textSecondaryOf(context),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Vui lòng liên hệ support@hueuni.edu.vn nếu bạn cần hỗ trợ hoặc khiếu nại.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textMutedOf(context),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.error,
                        ),
                        onPressed: onSignOut,
                        icon: const Icon(Icons.logout, size: 18),
                        label: const Text('Đăng xuất'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
