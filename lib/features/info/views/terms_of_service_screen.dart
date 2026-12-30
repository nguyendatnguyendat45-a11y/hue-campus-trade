import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/responsive_layout.dart';

class TermsOfServiceScreen extends StatelessWidget {
  const TermsOfServiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Điều khoản sử dụng')),
      body: SafeArea(
        child: ResponsiveCenterBox(
          maxWidth: 900,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header Badge & Title
                Container(
                  padding: const EdgeInsets.all(16),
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
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryTintOf(context),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.primaryLightOf(context),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          'QUY CHẾ NỘI BỘ • ĐẠI HỌC HUẾ',
                          style: TextStyle(
                            color: AppColors.primaryDarkOf(context),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Điều Khoản & Quy Chế Hoạt Động',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimaryOf(context),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Áp dụng cho toàn thể cán bộ, giảng viên và sinh viên các trường, khoa thành viên thuộc Đại học Huế khi tham gia sàn trao đổi CameraHub.',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondaryOf(context),
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 14,
                            color: AppColors.textMutedOf(context),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Cập nhật: Học kỳ I, Năm học 2026 - 2027',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textMutedOf(context),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Section 1
                const _SectionCard(
                  number: '01',
                  title: 'Đối tượng & Điều kiện tham gia',
                  icon: Icons.badge_outlined,
                  children: [
                    _BulletPoint(
                      'CameraHub là nền tảng trao đổi nội bộ, chỉ dành riêng cho sinh viên, học viên và cán bộ các trường đại học, khoa thuộc Đại học Huế.',
                    ),
                    _BulletPoint(
                      'Bắt buộc đăng ký tài khoản bằng email sinh viên chính thức (@...husc.edu.vn, @husc.edu.vn, @hce.edu.vn,...).',
                    ),
                    _BulletPoint(
                      'Mỗi thành viên chỉ được sở hữu 01 tài khoản gắn liền với Mã số sinh viên (MSSV) thực tế. Nghiêm cấm mượn hoặc tạo hộ tài khoản.',
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // Section 2
                _SectionCard(
                  number: '02',
                  title: 'Quy định hàng hóa & bài đăng',
                  icon: Icons.inventory_2_outlined,
                  children: [
                    Text(
                      '✅ Các mặt hàng ĐƯỢC PHÉP trao đổi:',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: AppColors.successOf(context),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const _BulletPoint(
                      'Máy ảnh DSLR, mirrorless, compact và máy phim.',
                    ),
                    const _BulletPoint('Ống kính, ngàm chuyển và kính lọc.'),
                    const _BulletPoint(
                      'Phụ kiện: pin, sạc, thẻ nhớ, tripod, gimbal, đèn flash, túi máy.',
                    ),
                    const _BulletPoint(
                      'Máy đã qua sử dụng phải ghi đúng số shot và lỗi (nếu có).',
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '❌ Các mặt hàng NGHIÊM CẤM TUYỆT ĐỐI:',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: AppColors.errorOf(context),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const _BulletPoint(
                      'Thiết bị quay lén, camera ngụy trang dùng để xâm phạm quyền riêng tư.',
                    ),
                    const _BulletPoint(
                      'Pin phồng, hư hỏng có nguy cơ cháy nổ; thiết bị đã bị khóa hoặc báo mất.',
                    ),
                    const _BulletPoint(
                      'Hàng giả, hàng nhái, tài sản trộm cắp hoặc không rõ nguồn gốc.',
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // Section 3
                const _SectionCard(
                  number: '03',
                  title: 'Quy tắc giao dịch & Văn hóa ứng xử',
                  icon: Icons.handshake_outlined,
                  children: [
                    _BulletPoint(
                      'Khuyến khích giao dịch trực tiếp (Face-to-Face) tại các cơ sở trường hoặc KTX (Đống Đa, Tây Lộc, Trường Bia...) để trực tiếp kiểm tra tình trạng hàng.',
                    ),
                    _BulletPoint(
                      'Tuyệt đối KHÔNG chuyển tiền cọc trước cho người lạ khi chưa xác minh rõ thông tin.',
                    ),
                    _BulletPoint(
                      'Giao tiếp văn minh, tôn trọng đồng môn. Nghiêm cấm ngôn từ xúc phạm, quấy rối hoặc kích động.',
                    ),
                    _BulletPoint(
                      'Người bán có trách nhiệm gỡ hoặc đánh dấu "Đã bán" khi sản phẩm không còn tồn tại.',
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // Section 4
                const _SectionCard(
                  number: '04',
                  title: 'Bảo mật thông tin & Quyền riêng tư',
                  icon: Icons.shield_outlined,
                  children: [
                    _BulletPoint(
                      'Thông tin sinh viên (MSSV, Họ tên, Trường) chỉ được sử dụng nhằm mục đích xác thực danh tính an toàn trong cộng đồng ĐH Huế.',
                    ),
                    _BulletPoint(
                      'Hệ thống cam kết không bán, không chia sẻ dữ liệu sinh viên cho bất kỳ bên quảng cáo thứ ba nào.',
                    ),
                    _BulletPoint(
                      'Thành viên tự chịu trách nhiệm bảo mật mật khẩu và thiết bị đăng nhập của mình.',
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // Section 5
                const _SectionCard(
                  number: '05',
                  title: 'Xử lý vi phạm & Trách nhiệm pháp lý',
                  icon: Icons.gavel_outlined,
                  children: [
                    _BulletPoint(
                      'Hành vi lừa đảo, tráo hàng, cung cấp thông tin sai lệch sẽ bị KHÓA TÀI KHOẢN VĨNH VIỄN ngay lập tức.',
                    ),
                    _BulletPoint(
                      'Trường hợp nghiêm trọng gây thiệt hại tài sản, Ban quản trị sẽ lập hồ sơ chuyển giao đến Phòng Công tác Sinh viên của Trường chủ quản và cơ quan công an địa phương xử lý theo Pháp luật.',
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Bottom note
                Container(
                  padding: const EdgeInsets.all(14),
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
                        Icons.verified,
                        color: AppColors.primaryOf(context),
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Cùng nhau xây dựng môi trường mua bán máy ảnh của sinh viên Đại học Huế văn minh, tiết kiệm và an toàn!',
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

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String number;
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _SectionCard({
    required this.number,
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderOf(context), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.primaryTintOf(context),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.primaryLightOf(context),
                    width: 1,
                  ),
                ),
                child: Center(
                  child: Text(
                    number,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryOf(context),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimaryOf(context),
                  ),
                ),
              ),
              Icon(icon, size: 20, color: AppColors.textMutedOf(context)),
            ],
          ),
          const SizedBox(height: 14),
          Divider(height: 1, color: AppColors.borderOf(context)),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }
}

class _BulletPoint extends StatelessWidget {
  final String text;

  const _BulletPoint(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 6, right: 10),
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: AppColors.primaryOf(context),
              shape: BoxShape.circle,
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondaryOf(context),
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
