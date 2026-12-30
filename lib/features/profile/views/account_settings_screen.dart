import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/error_formatter.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../../core/services/student_card_storage.dart';

class AccountSettingsScreen extends ConsumerStatefulWidget {
  const AccountSettingsScreen({super.key});

  @override
  ConsumerState<AccountSettingsScreen> createState() =>
      _AccountSettingsScreenState();
}

class _AccountSettingsScreenState
    extends ConsumerState<AccountSettingsScreen> {
  final _profileFormKey = GlobalKey<FormState>();
  final _passwordFormKey = GlobalKey<FormState>();

  final _fullNameController = TextEditingController();
  final _universityController = TextEditingController();
  final _phoneController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isSavingProfile = false;
  bool _isChangingPassword = false;
  bool _isUploadingStudentCard = false;
  bool _obscureNewPass = true;
  bool _obscureConfirmPass = true;
  bool _initialized = false;

  Future<void> _handleUploadStudentCard() async {
    try {
      final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (picked == null || !mounted) return;

      if (await picked.length() > StudentCardStorage.maxBytes) {
        throw const FormatException('Ảnh xác minh không được quá 10 MB.');
      }
      if (!mounted) return;
      final storage = ref.read(studentCardStorageProvider);
      setState(() => _isUploadingStudentCard = true);
      await storage.submit(await picked.readAsBytes());

      if (!mounted) return;
      ref.invalidate(currentProfileProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Đã gửi ảnh xác minh! Vui lòng chờ Quản trị viên xét duyệt.',
          ),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (error) {
      if (!mounted) return;
      final message = error is FormatException
          ? error.message
          : 'Không thể gửi ảnh xác minh. Vui lòng thử lại.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isUploadingStudentCard = false);
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _universityController.dispose();
    _phoneController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _initFromProfile() {
    if (_initialized) return;
    final profile = ref.read(currentProfileProvider).value;
    if (profile != null) {
      _fullNameController.text = profile.fullName;
      _universityController.text = profile.university;
      _phoneController.text = profile.phone ?? '';
      _initialized = true;
    }
  }

  Future<void> _handleSaveProfile() async {
    if (!_profileFormKey.currentState!.validate()) return;
    setState(() => _isSavingProfile = true);

    try {
      await ref.read(authControllerProvider).updateProfile(
            fullName: _fullNameController.text,
            university: _universityController.text,
            phone: _phoneController.text,
          );
      ref.invalidate(currentProfileProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cập nhật thông tin tài khoản thành công!'),
            backgroundColor: AppColors.success,
          ),
        );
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
      if (mounted) setState(() => _isSavingProfile = false);
    }
  }

  Future<void> _handleChangePassword() async {
    if (!_passwordFormKey.currentState!.validate()) return;
    setState(() => _isChangingPassword = true);

    try {
      await ref
          .read(authControllerProvider)
          .changePassword(newPassword: _newPasswordController.text);

      if (mounted) {
        _newPasswordController.clear();
        _confirmPasswordController.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đổi mật khẩu thành công!'),
            backgroundColor: AppColors.success,
          ),
        );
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
      if (mounted) setState(() => _isChangingPassword = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(currentProfileProvider);
    final user = ref.watch(supabaseClientProvider).auth.currentUser;
    _initFromProfile();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cài đặt tài khoản'),
      ),
      body: ResponsiveCenterBox(
        maxWidth: 700,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Verified Student Card
              profileAsync.when(
                data: (profile) {
                  final isVerified = profile?.isStudentVerified == true;
                  final isPending = profile?.isVerificationPending == true;
                  final isRejected = profile?.isVerificationRejected == true;
                  final cardUrl = profile?.studentCardUrl;
                  final rejectionNote = profile?.verificationNote;

                  final Color cardBg;
                  final Color cardBorder;
                  final IconData statusIcon;
                  final Color iconColor;
                  final String statusTitle;
                  final Color titleColor;
                  final String statusDescription;
                  final Color descriptionColor;

                  if (isVerified) {
                    cardBg = AppColors.primaryTintOf(context);
                    cardBorder = AppColors.primaryLightOf(context);
                    statusIcon = Icons.verified;
                    iconColor = AppColors.primaryOf(context);
                    statusTitle = 'Tài khoản đã xác thực';
                    titleColor = AppColors.primaryDarkOf(context);
                    statusDescription =
                        'Tài khoản của bạn đã được gắn huy hiệu tích xanh uy tín trên mọi tin đăng và phòng chat CameraHub.';
                    descriptionColor = AppColors.primaryDarkOf(context);
                  } else if (isPending) {
                    cardBg = AppColors.warningBgOf(context);
                    cardBorder = AppColors.warningOf(context).withValues(alpha: 0.4);
                    statusIcon = Icons.hourglass_top_rounded;
                    iconColor = AppColors.warningOf(context);
                    statusTitle = 'Đang chờ Admin xét duyệt';
                    titleColor = AppColors.textPrimaryOf(context);
                    statusDescription =
                        'Ảnh xác minh của bạn đã được gửi. Quản trị viên sẽ kiểm tra và kích hoạt huy hiệu tích xanh sau khi duyệt.';
                    descriptionColor = AppColors.textSecondaryOf(context);
                  } else if (isRejected) {
                    cardBg = AppColors.errorBgOf(context);
                    cardBorder = AppColors.errorOf(context).withValues(alpha: 0.4);
                    statusIcon = Icons.cancel_outlined;
                    iconColor = AppColors.errorOf(context);
                    statusTitle = 'Yêu cầu xác thực bị từ chối';
                    titleColor = AppColors.errorOf(context);
                    statusDescription = (rejectionNote != null &&
                            rejectionNote.trim().isNotEmpty)
                        ? 'Lý do từ chối: $rejectionNote\nVui lòng chụp lại ảnh rõ nét và gửi lại.'
                        : 'Ảnh xác minh chưa hợp lệ hoặc chưa rõ thông tin. Vui lòng chụp lại ảnh rõ nét và gửi lại.';
                    descriptionColor = AppColors.textSecondaryOf(context);
                  } else {
                    cardBg = AppColors.surfaceOf(context);
                    cardBorder = AppColors.borderOf(context);
                    statusIcon = Icons.verified_user_outlined;
                    iconColor = AppColors.textMutedOf(context);
                    statusTitle = 'Tài khoản chưa xác thực';
                    titleColor = AppColors.textPrimaryOf(context);
                    statusDescription =
                        'Gửi ảnh giấy tờ xác minh (CCCD / thẻ thành viên) để Quản trị viên xét duyệt huy hiệu tích xanh uy tín trên CameraHub.';
                    descriptionColor = AppColors.textSecondaryOf(context);
                  }

                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: cardBorder,
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              statusIcon,
                              color: iconColor,
                              size: 26,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          statusTitle,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 14.5,
                                            color: titleColor,
                                          ),
                                        ),
                                      ),
                                      if (isVerified) ...[
                                        const SizedBox(width: 4),
                                        Icon(Icons.check_circle,
                                            size: 14,
                                            color: AppColors.primaryOf(context)),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    user?.email ?? '',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondaryOf(context),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          statusDescription,
                          style: TextStyle(
                            fontSize: 12,
                            color: descriptionColor,
                            height: 1.4,
                          ),
                        ),
                        if (isPending &&
                            profile != null &&
                            cardUrl != null &&
                            cardUrl.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          if (StudentCardStorage.isCardPath(
                            cardUrl,
                            ownerId: profile.id,
                          ))
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: StudentCardPreview(
                                path: cardUrl,
                                ownerId: profile.id,
                                height: 120,
                              ),
                            )
                          else
                            const Text(
                              'Không thể hiển thị ảnh thẻ cũ. Hãy gửi lại ảnh để được duyệt.',
                            ),
                        ],
                        if (!isVerified) ...[
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: _isUploadingStudentCard
                                  ? null
                                  : _handleUploadStudentCard,
                              icon: _isUploadingStudentCard
                                  ? const SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    )
                                  : const Icon(Icons.badge_outlined, size: 16),
                              label: Text(
                                _isUploadingStudentCard
                                    ? 'Đang tải ảnh xác minh...'
                                    : isPending
                                        ? 'Gửi lại ảnh xác minh khác'
                                        : isRejected
                                            ? 'Tải lại ảnh xác minh'
                                            : 'Gửi ảnh xác minh để Admin duyệt',
                                style: const TextStyle(fontSize: 12.5),
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: isRejected
                                    ? AppColors.errorOf(context)
                                    : AppColors.primaryOf(context),
                                side: BorderSide(
                                  color: isRejected
                                      ? AppColors.errorOf(context)
                                      : AppColors.primaryOf(context),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                },
                loading: () => const SizedBox.shrink(),
                error: (_, _) => const SizedBox.shrink(),
              ),
              const SizedBox(height: 16),

              // Profile Info Form
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceOf(context),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.borderOf(context)),
                ),
                child: Form(
                  key: _profileFormKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Thông tin cá nhân',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimaryOf(context),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _fullNameController,
                        decoration: const InputDecoration(
                          labelText: 'Họ và tên *',
                          prefixIcon: Icon(Icons.person_outline, size: 20),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Vui lòng nhập họ và tên';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _universityController,
                        decoration: const InputDecoration(
                          labelText: 'Khu vực / Thành phố',
                          hintText: 'VD: TP. Huế, Hà Nội, TP. HCM...',
                          prefixIcon:
                              Icon(Icons.location_on_outlined, size: 20),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Số điện thoại liên hệ',
                          hintText: '09xxxxxxxx',
                          prefixIcon: Icon(Icons.phone_outlined, size: 20),
                        ),
                      ),
                      const SizedBox(height: 18),
                      FilledButton(
                        onPressed:
                            _isSavingProfile ? null : _handleSaveProfile,
                        child: _isSavingProfile
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('Lưu thay đổi'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Change Password Form
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceOf(context),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.borderOf(context)),
                ),
                child: Form(
                  key: _passwordFormKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Đổi mật khẩu',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimaryOf(context),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _newPasswordController,
                        obscureText: _obscureNewPass,
                        decoration: InputDecoration(
                          labelText: 'Mật khẩu mới *',
                          prefixIcon:
                              const Icon(Icons.lock_outline, size: 20),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureNewPass
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              size: 20,
                            ),
                            onPressed: () => setState(
                                () => _obscureNewPass = !_obscureNewPass),
                          ),
                        ),
                        validator: (val) {
                          if (val == null || val.isEmpty) {
                            return 'Vui lòng nhập mật khẩu mới';
                          }
                          if (val.length < 6) {
                            return 'Mật khẩu tối thiểu 6 ký tự';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _confirmPasswordController,
                        obscureText: _obscureConfirmPass,
                        decoration: InputDecoration(
                          labelText: 'Xác nhận mật khẩu mới *',
                          prefixIcon: const Icon(Icons.lock_reset, size: 20),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureConfirmPass
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              size: 20,
                            ),
                            onPressed: () => setState(() =>
                                _obscureConfirmPass = !_obscureConfirmPass),
                          ),
                        ),
                        validator: (val) {
                          if (val != _newPasswordController.text) {
                            return 'Mật khẩu xác nhận không khớp';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 18),
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                        ),
                        onPressed: _isChangingPassword
                            ? null
                            : _handleChangePassword,
                        child: _isChangingPassword
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2),
                              )
                            : const Text('Cập nhật mật khẩu'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
