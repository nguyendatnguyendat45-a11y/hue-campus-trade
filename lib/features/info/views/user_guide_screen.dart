import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/responsive_layout.dart';

class UserGuideScreen extends StatelessWidget {
  const UserGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Hướng dẫn sử dụng'),
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            labelColor: AppColors.primaryOf(context),
            unselectedLabelColor: AppColors.textSecondaryOf(context),
            indicatorColor: AppColors.primaryOf(context),
            indicatorWeight: 2.5,
            labelStyle: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
            unselectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 13,
            ),
            tabs: const [
              Tab(text: 'Dành cho Người mua'),
              Tab(text: 'Dành cho Người bán'),
              Tab(text: 'Câu hỏi thường gặp (FAQ)'),
            ],
          ),
        ),
        body: const ResponsiveCenterBox(
          maxWidth: 900,
          child: TabBarView(
            children: [_BuyerGuideTab(), _SellerGuideTab(), _FaqTab()],
          ),
        ),
      ),
    );
  }
}

// ----------------------------------------------------
// TAB 1: NGƯỜI MUA
// ----------------------------------------------------
class _BuyerGuideTab extends StatelessWidget {
  const _BuyerGuideTab();

  @override
  Widget build(BuildContext context) {
    return const SingleChildScrollView(
      padding: EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StepCard(
            step: 'Bước 1',
            title: 'Tìm máy ảnh, ống kính & phụ kiện',
            icon: Icons.search_rounded,
            description: 'Gõ tên sản phẩm (ví dụ: "Sony A7 III", "Canon 50mm", "tripod") vào thanh tìm kiếm trên Trang chủ. Bạn có thể bấm chọn theo Danh mục (máy ảnh, ống kính, phụ kiện) để lọc nhanh.',
          ),
          SizedBox(height: 14),
          _StepCard(
            step: 'Bước 2',
            title: 'Xem kỹ thông tin & Trường của người bán',
            icon: Icons.info_outline_rounded,
            description: 'Mỗi sản phẩm đều hiển thị rõ mức giá, tình trạng sử dụng và trường thành viên của bạn bán (ví dụ: Trường ĐH Khoa học, Sư phạm, Y Dược...). Ưu tiên chọn người bán cùng trường hoặc gần cơ sở học của bạn để tiện hẹn gặp.',
          ),
          SizedBox(height: 14),
          _StepCard(
            step: 'Bước 3',
            title: 'Nhắn tin trực tiếp qua Chat Realtime',
            icon: Icons.chat_bubble_outline_rounded,
            description: 'Bấm nút "Nhắn tin" ngay dưới bài đăng để trao đổi với người bán. Thỏa thuận về tình trạng sản phẩm (số shot, cảm biến, mốc hay xước ống kính), giá cả và hẹn địa điểm gặp mặt.',
          ),
          SizedBox(height: 14),
          _StepCard(
            step: 'Bước 4',
            title: 'Gặp mặt trực tiếp & Thanh toán',
            icon: Icons.payments_outlined,
            description: 'Hẹn gặp tại thư viện, sảnh trường hoặc căng-tin. Chụp thử, kiểm tra cảm biến, lấy nét, ống kính và pin trước khi thanh toán bằng tiền mặt hoặc chuyển khoản MoMo / ngân hàng.',
          ),
        ],
      ),
    );
  }
}

// ----------------------------------------------------
// TAB 2: NGƯỜI BÁN
// ----------------------------------------------------
class _SellerGuideTab extends StatelessWidget {
  const _SellerGuideTab();

  @override
  Widget build(BuildContext context) {
    return const SingleChildScrollView(
      padding: EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StepCard(
            step: 'Bước 1',
            title: 'Chụp ảnh sản phẩm rõ nét',
            icon: Icons.camera_alt_outlined,
            description: 'Chụp ảnh thật dưới ánh sáng tự nhiên. Chụp đủ các mặt thân máy, ngàm, cảm biến, ống kính và phụ kiện đi kèm để người mua an tâm.',
          ),
          SizedBox(height: 14),
          _StepCard(
            step: 'Bước 2',
            title: 'Vào mục "Đăng tin" (+)',
            icon: Icons.add_circle_outline_rounded,
            description: 'Bấm vào biểu tượng dấu (+) ở thanh điều hướng dưới cùng. Điền tiêu đề ngắn gọn nhưng đủ ý (ví dụ: "Sony A6400 kèm kit 16-50mm, 8.000 shot").',
          ),
          SizedBox(height: 14),
          _StepCard(
            step: 'Bước 3',
            title: 'Chọn đúng danh mục & Đặt giá hợp lý',
            icon: Icons.sell_outlined,
            description: 'Chọn danh mục phù hợp. Ghi rõ số shot, tình trạng, bảo hành và đặt giá sát thị trường để máy nhanh có chủ mới.',
          ),
          SizedBox(height: 14),
          _StepCard(
            step: 'Bước 4',
            title: 'Quản lý tin đăng & Đánh dấu đã bán',
            icon: Icons.check_circle_outline_rounded,
            description: 'Sau khi giao dịch thành công, vào mục "Tài khoản" -> "Tin đăng của tôi" để bấm "Đánh dấu đã bán". Việc này giúp bạn không bị làm phiền bởi các tin nhắn hỏi mua sau đó.',
          ),
        ],
      ),
    );
  }
}

// ----------------------------------------------------
// TAB 4: FAQ (CÂU HỎI THƯỜNG GẶP)
// ----------------------------------------------------
class _FaqTab extends StatelessWidget {
  const _FaqTab();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: const [
        _FaqAccordion(
          question: 'Tôi dùng email cá nhân Gmail có đăng ký được không?',
          answer: 'Không. Để đảm bảo 100% người dùng là cán bộ và sinh viên thực sự thuộc Đại học Huế nhằm ngăn chặn lừa đảo từ bên ngoài, hệ thống bắt buộc sử dụng email sinh viên do nhà trường cấp có đuôi @...husc.edu.vn.',
        ),
        _FaqAccordion(
          question: 'Đăng tin bán trên CameraHub có mất phí không?',
          answer: 'Hoàn toàn miễn phí 100%. Đây là nền tảng phi lợi nhuận giúp sinh viên Đại học Huế mua bán thiết bị nhiếp ảnh.',
        ),
        _FaqAccordion(
          question: 'Làm thế nào để đổi trường hoặc sửa thông tin cá nhân?',
          answer: 'Bạn có thể vào mục "Tài khoản" -> "Cài đặt tài khoản" để cập nhật số điện thoại và thông tin liên hệ. Đối với thông tin Trường và MSSV, nếu có sai sót bạn vui lòng liên hệ Ban quản trị để được hỗ trợ xác minh lại.',
        ),
        _FaqAccordion(
          question: 'Tôi phát hiện người dùng lừa đảo thì xử lý thế nào?',
          answer: 'Bạn hãy chụp lại bằng chứng tin nhắn hoặc giao dịch, sau đó liên hệ qua email hỗ trợ của dự án. Tài khoản vi phạm sẽ bị khóa vĩnh viễn và báo cáo về Phòng Công tác Học sinh - Sinh viên của trường tương ứng.',
        ),
      ],
    );
  }
}

// ----------------------------------------------------
// HELPER WIDGETS
// ----------------------------------------------------
class _StepCard extends StatelessWidget {
  final String step;
  final String title;
  final IconData icon;
  final String description;

  const _StepCard({
    required this.step,
    required this.title,
    required this.icon,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderSubtleOf(context), width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primaryTintOf(context),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.primaryTintOf(context),
                width: 1,
              ),
            ),
            child: Icon(icon, color: AppColors.primaryOf(context), size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryTintOf(context),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    step.toUpperCase(),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryDarkOf(context),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimaryOf(context),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondaryOf(context),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FaqAccordion extends StatelessWidget {
  final String question;
  final String answer;

  const _FaqAccordion({required this.question, required this.answer});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderSubtleOf(context), width: 1),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        childrenPadding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
        iconColor: AppColors.primaryOf(context),
        collapsedIconColor: AppColors.textMutedOf(context),
        title: Text(
          question,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimaryOf(context),
          ),
        ),
        children: [
          Text(
            answer,
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textSecondaryOf(context),
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}
