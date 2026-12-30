import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/hue_universities.dart';
import '../../../core/utils/error_formatter.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../info/views/terms_of_service_screen.dart';
import '../../info/views/user_guide_screen.dart';
import '../controllers/auth_controller.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _universityController = TextEditingController();
  final _studentIdController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  HueUniversity? _selectedUniversity;
  bool _obscurePassword = true;
  bool _isLoading = false;

  int _calculatePasswordStrength(String password) {
    if (password.isEmpty) return 0;
    int score = 0;
    if (password.length >= 8) score++;
    if (RegExp(r'[a-z]').hasMatch(password) &&
        RegExp(r'[A-Z]').hasMatch(password)) {
      score++;
    }
    if (RegExp(r'[0-9]').hasMatch(password)) score++;
    if (RegExp(r'[!@#\$%^&*(),.?":{}|<>]').hasMatch(password)) score++;
    return score;
  }

  String _getPasswordStrengthLabel(int score) {
    switch (score) {
      case 1:
        return 'Yếu';
      case 2:
        return 'Trung bình';
      case 3:
        return 'Khá';
      case 4:
        return 'Rất mạnh';
      default:
        return '';
    }
  }

  Color _getPasswordStrengthColor(int score) {
    switch (score) {
      case 1:
        return AppColors.error;
      case 2:
        return AppColors.warning;
      case 3:
        return const Color(0xFF0D9488); // Teal
      case 4:
        return AppColors.success;
      default:
        return AppColors.border;
    }
  }

  Widget _buildPasswordStrengthIndicator() {
    final password = _passwordController.text;
    if (password.isEmpty) return const SizedBox.shrink();

    final score = _calculatePasswordStrength(password);
    final color = _getPasswordStrengthColor(score);
    final label = _getPasswordStrengthLabel(score);

    final hasMinLength = password.length >= 8;
    final hasUpperLower =
        RegExp(r'[a-z]').hasMatch(password) &&
        RegExp(r'[A-Z]').hasMatch(password);
    final hasDigitOrSpecial =
        RegExp(r'[0-9]').hasMatch(password) ||
        RegExp(r'[!@#\$%^&*(),.?":{}|<>]').hasMatch(password);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Độ bảo mật mật khẩu:',
              style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: List.generate(4, (index) {
            final isFilled = index < score;
            return Expanded(
              child: Container(
                height: 4,
                margin: EdgeInsets.only(right: index < 3 ? 4 : 0),
                decoration: BoxDecoration(
                  color: isFilled ? color : AppColors.borderOf(context),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 4,
          children: [
            _buildCriteriaItem('Tối thiểu 8 ký tự', hasMinLength),
            _buildCriteriaItem('Chữ hoa & thường', hasUpperLower),
            _buildCriteriaItem('Số hoặc ký tự đặc biệt', hasDigitOrSpecial),
          ],
        ),
      ],
    );
  }

  Widget _buildCriteriaItem(String title, bool isMet) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          isMet ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
          size: 13,
          color: isMet ? AppColors.success : AppColors.textMutedOf(context),
        ),
        const SizedBox(width: 4),
        Text(
          title,
          style: TextStyle(
            fontSize: 11,
            color: isMet
                ? AppColors.textPrimaryOf(context)
                : AppColors.textMutedOf(context),
            fontWeight: isMet ? FontWeight.w500 : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _universityController.dispose();
    _studentIdController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _onStudentIdOrUniversityChanged() {
    final mssv = _studentIdController.text.trim().toLowerCase();
    if (_selectedUniversity != null && mssv.isNotEmpty) {
      // Tự động gợi ý email theo format của trường Đại học Huế
      if (_emailController.text.isEmpty ||
          HueUniversity.isValidHueEmail(_emailController.text)) {
        setState(() {
          _emailController.text = '$mssv@${_selectedUniversity!.emailDomain}';
        });
      }
    }
  }

  void _showUniversityPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceOf(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        String searchQuery = '';
        return StatefulBuilder(
          builder: (context, setModalState) {
            final filtered = HueUniversity.list.where((u) {
              final query = searchQuery.toLowerCase().trim();
              return u.name.toLowerCase().contains(query) ||
                  u.code.toLowerCase().contains(query);
            }).toList();

            return DraggableScrollableSheet(
              initialChildSize: 0.75,
              minChildSize: 0.5,
              maxChildSize: 0.9,
              expand: false,
              builder: (context, scrollController) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      const SizedBox(height: 12),
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.borderOf(context),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Chọn Trường / Đơn vị thuộc Đại học Huế',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimaryOf(context),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        decoration: InputDecoration(
                          hintText:
                              'Tìm kiếm trường (VD: HUSC, Kinh tế, Y Dược...)',
                          prefixIcon: const Icon(Icons.search, size: 20),
                          filled: true,
                          fillColor: AppColors.backgroundOf(context),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: AppColors.borderOf(context),
                            ),
                          ),
                        ),
                        onChanged: (val) {
                          setModalState(() {
                            searchQuery = val;
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: ListView.separated(
                          controller: scrollController,
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final uni = filtered[index];
                            final isSelected =
                                _selectedUniversity?.id == uni.id;

                            return ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              leading: Container(
                                width: 68,
                                height: 32,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: AppColors.primaryTintOf(context),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: AppColors.primaryLightOf(context),
                                    width: 1,
                                  ),
                                ),
                                child: Text(
                                  uni.code,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: AppColors.primaryOf(context),
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              title: Text(
                                uni.name,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? AppColors.primaryOf(context)
                                      : AppColors.textPrimaryOf(context),
                                ),
                              ),
                              subtitle: Text(
                                'Email: @${uni.emailDomain}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondaryOf(context),
                                ),
                              ),
                              trailing: isSelected
                                  ? const Icon(
                                      Icons.check,
                                      color: AppColors.primary,
                                      size: 20,
                                    )
                                  : null,
                              onTap: () {
                                setState(() {
                                  _selectedUniversity = uni;
                                  _universityController.text = uni.name;
                                });
                                _onStudentIdOrUniversityChanged();
                                Navigator.pop(ctx);
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      await ref
          .read(authControllerProvider)
          .signUp(
            email: _emailController.text.trim().toLowerCase(),
            password: _passwordController.text,
            fullName: _fullNameController.text.trim(),
            university: _universityController.text,
            studentId: _studentIdController.text.trim().toUpperCase(),
            phone: _phoneController.text.trim(),
          );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đăng ký thành công! Hãy đăng nhập để bắt đầu.'),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.pop(context);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tạo tài khoản CameraHub')),
      body: SafeArea(
        child: ResponsiveCenterBox(
          maxWidth: 580,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 20.0,
              vertical: 16.0,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Banner nhắc nhở chỉ dành riêng cho sinh viên Đại học Huế
                  Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryTintOf(context),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.primaryLightOf(context),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.verified_user_outlined,
                          size: 20,
                          color: AppColors.primaryOf(context),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Mua bán máy ảnh, ống kính trong cộng đồng sinh viên Đại học Huế.',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryDarkOf(context),
                              height: 1.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Container 1: Thông tin sinh viên Đại học Huế
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceOf(context),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.borderOf(context),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: AppColors.primaryTintOf(context),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Icon(
                                Icons.school,
                                size: 18,
                                color: AppColors.primaryOf(context),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Thông tin người mua bán',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimaryOf(context),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _fullNameController,
                          decoration: const InputDecoration(
                            label: Text.rich(
                              TextSpan(
                                text: 'Họ và tên ',
                                children: [
                                  TextSpan(
                                    text: '*',
                                    style: TextStyle(color: AppColors.error),
                                  ),
                                ],
                              ),
                            ),
                            hintText: 'Nguyễn Văn A',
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

                        // Trường chọn đơn vị thuộc Đại học Huế
                        TextFormField(
                          controller: _universityController,
                          readOnly: true,
                          onTap: _showUniversityPicker,
                          decoration: const InputDecoration(
                            label: Text.rich(
                              TextSpan(
                                text: 'Trường / Khoa trực thuộc ',
                                children: [
                                  TextSpan(
                                    text: '*',
                                    style: TextStyle(color: AppColors.error),
                                  ),
                                ],
                              ),
                            ),
                            hintText: 'Bấm để chọn trường trong ĐH Huế',
                            prefixIcon: Icon(
                              Icons.account_balance_outlined,
                              size: 20,
                            ),
                            suffixIcon: Icon(
                              Icons.arrow_drop_down,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'Vui lòng chọn trường đại học';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),

                        TextFormField(
                          controller: _studentIdController,
                          textCapitalization: TextCapitalization.characters,
                          decoration: const InputDecoration(
                            label: Text.rich(
                              TextSpan(
                                text: 'Mã số sinh viên (MSSV) ',
                                children: [
                                  TextSpan(
                                    text: '*',
                                    style: TextStyle(color: AppColors.error),
                                  ),
                                ],
                              ),
                            ),
                            hintText:
                                'VD: 23T1080051 (nhập hoa hay thường đều được)',
                            prefixIcon: Icon(Icons.badge_outlined, size: 20),
                          ),
                          onChanged: (_) => _onStudentIdOrUniversityChanged(),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'Vui lòng nhập Mã số sinh viên';
                            }
                            final clean = val.trim();
                            if (clean.length < 5 || clean.length > 15) {
                              return 'MSSV phải có độ dài từ 5 đến 15 ký tự';
                            }
                            final regex = RegExp(r'^[a-zA-Z0-9]+$');
                            if (!regex.hasMatch(clean)) {
                              return 'MSSV chỉ gồm chữ cái và số';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),

                        TextFormField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            labelText: 'Số điện thoại',
                            hintText: '09xxxxxxxx',
                            prefixIcon: Icon(Icons.phone_outlined, size: 20),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Container 2: Email sinh viên Đại học Huế
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceOf(context),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.borderOf(context),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Email sinh viên & Mật khẩu',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimaryOf(context),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            label: const Text.rich(
                              TextSpan(
                                text: 'Email sinh viên ĐH Huế ',
                                children: [
                                  TextSpan(
                                    text: '*',
                                    style: TextStyle(color: AppColors.error),
                                  ),
                                ],
                              ),
                            ),
                            hintText: _selectedUniversity != null
                                ? 'mssv@${_selectedUniversity!.emailDomain}'
                                : 'mssv@husc.edu.vn hoặc @hueuni.edu.vn',
                            prefixIcon: const Icon(
                              Icons.email_outlined,
                              size: 20,
                            ),
                          ),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'Vui lòng nhập email sinh viên';
                            }
                            final clean = val.trim().toLowerCase();
                            if (!HueUniversity.isValidHueEmail(clean)) {
                              return 'Email phải có đuôi thuộc ĐH Huế (ví dụ: @husc.edu.vn, @hce.edu.vn, @hueuni.edu.vn)';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            label: const Text.rich(
                              TextSpan(
                                text: 'Mật khẩu ',
                                children: [
                                  TextSpan(
                                    text: '*',
                                    style: TextStyle(color: AppColors.error),
                                  ),
                                ],
                              ),
                            ),
                            prefixIcon: const Icon(
                              Icons.lock_outline,
                              size: 20,
                            ),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                size: 20,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                            ),
                          ),
                          validator: (val) {
                            if (val == null || val.isEmpty) {
                              return 'Vui lòng nhập mật khẩu';
                            }
                            if (val.length < 6) {
                              return 'Mật khẩu tối thiểu 6 ký tự';
                            }
                            return null;
                          },
                        ),
                        _buildPasswordStrengthIndicator(),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _confirmPasswordController,
                          obscureText: _obscurePassword,
                          decoration: const InputDecoration(
                            label: Text.rich(
                              TextSpan(
                                text: 'Xác nhận mật khẩu ',
                                children: [
                                  TextSpan(
                                    text: '*',
                                    style: TextStyle(color: AppColors.error),
                                  ),
                                ],
                              ),
                            ),
                            prefixIcon: Icon(
                              Icons.lock_clock_outlined,
                              size: 20,
                            ),
                          ),
                          validator: (val) {
                            if (val != _passwordController.text) {
                              return 'Mật khẩu xác nhận không khớp';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  FilledButton(
                    onPressed: _isLoading ? null : _handleRegister,
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Đăng ký tài khoản'),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'Bằng việc đăng ký, bạn đồng ý với ',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondaryOf(context),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const TermsOfServiceScreen(),
                            ),
                          );
                        },
                        child: Text(
                          'Điều khoản sử dụng',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.primaryOf(context),
                            fontWeight: FontWeight.w600,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                      Text(
                        ' & ',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondaryOf(context),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const UserGuideScreen(),
                            ),
                          );
                        },
                        child: Text(
                          'Quy chế sinh viên ĐH Huế',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.primaryOf(context),
                            fontWeight: FontWeight.w600,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
