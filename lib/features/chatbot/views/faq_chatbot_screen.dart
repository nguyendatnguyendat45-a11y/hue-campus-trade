import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

/// Trợ lý hỏi đáp CameraHub: trả lời các câu hỏi thường gặp bằng cách
/// so khớp từ khóa (không dấu), không cần khóa API hay kết nối mạng.
class FaqChatbotScreen extends StatefulWidget {
  const FaqChatbotScreen({super.key});

  @override
  State<FaqChatbotScreen> createState() => _FaqChatbotScreenState();
}

class _Msg {
  final String text;
  final bool fromUser;

  const _Msg(this.text, {required this.fromUser});
}

class _Faq {
  final String question;
  final List<String> keywords;
  final String answer;

  const _Faq({
    required this.question,
    required this.keywords,
    required this.answer,
  });
}

const List<_Faq> _faqs = [
  _Faq(
    question: 'Cách đăng tin',
    keywords: [
      'dang tin',
      'dang bai',
      'dang ban',
      'thanh ly',
      'ban may',
      'ban lens',
      'ong kinh',
      'dang san pham',
    ],
    answer:
        'Bấm “Đăng tin” (nút dấu + ở thanh dưới cùng), chọn danh mục (Máy ảnh, Ống kính, Phụ kiện...), thêm ảnh thực tế, nhập tiêu đề, giá và tình trạng thiết bị rồi đăng.\n\n'
        'Mẹo: Nên chụp rõ ngoại hình, kính trước/sau của lens và ghi kèm số shot (nếu có) để người mua dễ quyết định.',
  ),
  _Faq(
    question: 'Tích xanh uy tín',
    keywords: [
      'tich xanh',
      'xac thuc',
      'verified',
      'huy hieu',
      'uy tin',
      'duyet',
    ],
    answer:
        'Tích xanh là huy hiệu xác thực tài khoản uy tín trên CameraHub.\n\n'
        'Để gửi yêu cầu xác thực, bạn vào tab Tài khoản → Cài đặt tài khoản và cập nhật thông tin xác minh theo hướng dẫn để quản trị viên xét duyệt.',
  ),
  _Faq(
    question: 'Đăng ký tài khoản',
    keywords: [
      'dang ky',
      'tao tai khoan',
      'email',
      'dang nhap',
      'quen mat khau',
      'mat khau',
    ],
    answer:
        'Bạn có thể đăng ký nhanh bằng email cá nhân để mua bán và nhắn tin trên CameraHub.\n\n'
        'Nếu quên mật khẩu, ở màn hình đăng nhập chọn “Quên mật khẩu?” và làm theo hướng dẫn.',
  ),
  _Faq(
    question: 'Tìm kiếm & lọc tin',
    keywords: [
      'tim kiem',
      'bo loc',
      'loc theo',
      'loc gia',
      'sap xep',
      'khoang gia',
      'tim may',
      'tim lens',
      'sony',
      'canon',
      'fujifilm',
      'nikon',
    ],
    answer:
        'Dùng thanh tìm kiếm ở trang chủ để tìm nhanh theo tên máy ảnh, ống kính hoặc hãng (Sony, Canon, Fujifilm, Nikon, Sigma...).\n\n'
        'Bấm “Bộ lọc nâng cao” để lọc theo khoảng giá, danh mục và sắp xếp theo mới nhất, giá tăng dần hoặc giảm dần.',
  ),
  _Faq(
    question: 'Nhắn tin cho người bán',
    keywords: [
      'nhan tin',
      'chat',
      'lien he',
      'nguoi ban',
      'gui anh',
      'tin nhan',
    ],
    answer:
        'Mở bài đăng và bấm nhắn tin cho người bán, các cuộc trò chuyện nằm ở tab Tin nhắn.\n\n'
        'Trong khung chat bạn có thể yêu cầu người bán gửi thêm ảnh chi tiết tình trạng body, mặt kính ống kính hoặc trao đổi giá trực tiếp.',
  ),
  _Faq(
    question: 'Hẹn xem & test máy',
    keywords: [
      'hen gap',
      'dia diem',
      'giao dich',
      'diem hen',
      'gap mat',
      'hen o dau',
      'test may',
    ],
    answer:
        'Bạn có thể dùng nút “Hẹn địa điểm giao dịch” trong khung chat để chọn điểm hẹn thuận tiện.\n\n'
        'Mẹo an toàn: ưu tiên hẹn tại quán cà phê, trung tâm thương mại hoặc nơi đông người vào ban ngày để thoải mái kiểm tra máy và ống kính.',
  ),
  _Faq(
    question: 'Kiểm tra máy & ống kính',
    keywords: [
      'kiem tra',
      'test',
      'cam bien',
      'moc',
      're tre',
      'man trap',
      'shot',
      'lay net',
      'coc',
    ],
    answer:
        'Trước khi thanh toán, bạn nên kiểm tra trực tiếp:\n'
        '• Body: ngoại hình, màn hình, cảm biến (không trầy/bụi nặng), màn trập và các nút bấm.\n'
        '• Ống kính: soi đèn xem kính có mốc, rễ tre hay trầy xước không, thử lấy nét tự động và vòng zoom.\n'
        '• Tuyệt đối không chuyển tiền cọc trước qua mạng cho người lạ.',
  ),
  _Faq(
    question: 'Đổi trạng thái tin đăng',
    keywords: [
      'da ban',
      'giu cho',
      'an tin',
      'trang thai',
      'het hang',
      'tin dang cua toi',
      'sua tin',
      'xoa tin',
    ],
    answer:
        'Vào tab Tài khoản → “Tin đăng của tôi”. Mỗi tin có thể đổi nhanh giữa 4 trạng thái: Còn hàng, Đang giữ chỗ, Đã bán và Tạm ẩn (ẩn khỏi trang chủ khi bạn tạm ngưng giao dịch).',
  ),
  _Faq(
    question: 'Đánh giá người bán',
    keywords: ['danh gia', 'review', 'xep hang', 'nhan xet'],
    answer:
        'Ở trang chi tiết sản phẩm, bấm “Viết đánh giá”, chọn từ 1 đến 5 sao và để lại nhận xét. Mỗi người chỉ được đánh giá một lần cho mỗi sản phẩm. Điểm uy tín của người bán được cập nhật tự động.',
  ),
  _Faq(
    question: 'Báo cáo vi phạm',
    keywords: [
      'bao cao',
      'lua dao',
      'gian lan',
      'vi pham',
      'khong an toan',
      'quay roi',
      'hang gia',
    ],
    answer:
        'Nếu gặp bài đăng gian lận, thông tin sai sự thật hoặc bị quấy rối, bạn hãy báo cáo bài đăng đó. Quản trị viên sẽ xem xét và xử lý hoặc khóa tài khoản vi phạm.\n\n'
        'Xem thêm mục “Hướng dẫn sử dụng & Mẹo an toàn” trong tab Tài khoản.',
  ),
  _Faq(
    question: 'Xem tin đã lưu',
    keywords: ['tin da luu', 'da luu', 'luu tin', 'luu bai', 'yeu thich'],
    answer:
        'Bấm biểu tượng trái tim trên thẻ sản phẩm để lưu. Muốn xem lại, vào tab Tài khoản → “Tin đã lưu”.',
  ),
  _Faq(
    question: 'Đổi giao diện sáng/tối',
    keywords: [
      'giao dien',
      'che do toi',
      'dark mode',
      'che do sang',
      'giao dien toi',
    ],
    answer:
        'Vào tab Tài khoản → “Chế độ giao diện” rồi chọn Sáng, Tối hoặc Theo hệ thống.',
  ),
];

const Map<String, String> _accentGroups = {
  'a': 'àáạảãâầấậẩẫăằắặẳẵ',
  'e': 'èéẹẻẽêềếệểễ',
  'i': 'ìíịỉĩ',
  'o': 'òóọỏõôồốộổỗơờớợởỡ',
  'u': 'ùúụủũưừứựửữ',
  'y': 'ỳýỵỷỹ',
  'd': 'đ',
};

/// Chuyển về chữ thường, bỏ dấu tiếng Việt để so khớp từ khóa dễ hơn.
String _normalize(String input) {
  var s = input.toLowerCase();
  _accentGroups.forEach((plain, accented) {
    for (final ch in accented.split('')) {
      s = s.replaceAll(ch, plain);
    }
  });
  return s;
}

const List<String> _greetings = ['xin', 'chao', 'hello', 'hi', 'alo', 'hey'];
const List<String> _thanks = ['cam on', 'thanks', 'thank'];

String _reply(String text) {
  final q = _normalize(text);
  final words = q.split(RegExp(r'\s+'));

  _Faq? best;
  var bestScore = 0;
  for (final faq in _faqs) {
    var score = 0;
    for (final k in faq.keywords) {
      if (q.contains(k)) score += k.length > 6 ? 2 : 1;
    }
    if (score > bestScore) {
      best = faq;
      bestScore = score;
    }
  }
  if (best != null) return best.answer;

  if (words.length <= 4 && words.any(_greetings.contains)) {
    return 'Chào bạn! Mình có thể giúp bạn về đăng tin máy ảnh & ống kính, kiểm tra thiết bị, tìm kiếm, nhắn tin và các tính năng khác của CameraHub. Bạn muốn hỏi gì?';
  }
  if (_thanks.any(q.contains)) {
    return 'Không có gì nhé! Cần gì thêm bạn cứ hỏi mình.';
  }
  return 'Mình chưa hiểu câu hỏi này. Bạn thử chọn một câu gợi ý bên dưới, hoặc hỏi ngắn gọn hơn, ví dụ “cách đăng tin” hay “kiểm tra máy”.';
}

class _FaqChatbotScreenState extends State<FaqChatbotScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scroll = ScrollController();
  final List<_Msg> _messages = [
    const _Msg(
      'Xin chào! Mình là trợ lý CameraHub. Bạn có thể hỏi mình về cách đăng bán máy ảnh/ống kính, kiểm tra thiết bị, tìm kiếm, nhắn tin hay giao dịch an toàn.',
      fromUser: false,
    ),
  ];
  bool _typing = false;

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send(String raw) {
    final text = raw.trim();
    if (text.isEmpty || _typing) return;
    _controller.clear();
    setState(() {
      _messages.add(_Msg(text, fromUser: true));
      _typing = true;
    });
    _scrollToEnd();
    Future.delayed(const Duration(milliseconds: 450), () {
      if (!mounted) return;
      setState(() {
        _messages.add(_Msg(_reply(text), fromUser: false));
        _typing = false;
      });
      _scrollToEnd();
    });
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Trợ lý CameraHub')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              itemCount: _messages.length + (_typing ? 1 : 0),
              itemBuilder: (context, index) {
                if (index >= _messages.length) {
                  return _buildBubble(
                    context,
                    const _Msg('Đang trả lời...', fromUser: false),
                    muted: true,
                  );
                }
                return _buildBubble(context, _messages[index]);
              },
            ),
          ),
          SizedBox(
            height: 46,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _faqs.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final q = _faqs[index].question;
                return ActionChip(label: Text(q), onPressed: () => _send(q));
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      textInputAction: TextInputAction.send,
                      onSubmitted: _send,
                      decoration: const InputDecoration(
                        hintText: 'Nhập câu hỏi của bạn...',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: () => _send(_controller.text),
                    icon: const Icon(Icons.send_rounded),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBubble(BuildContext context, _Msg msg, {bool muted = false}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fromUser = msg.fromUser;
    final userText = isDark ? const Color(0xFF1F1008) : Colors.white;

    return Align(
      alignment: fromUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 300),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: fromUser
              ? AppColors.primaryOf(context)
              : AppColors.surfaceOf(context),
          border: fromUser
              ? null
              : Border.all(color: AppColors.borderOf(context)),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(fromUser ? 18 : 4),
            bottomRight: Radius.circular(fromUser ? 4 : 18),
          ),
        ),
        child: Text(
          msg.text,
          style: TextStyle(
            fontSize: 14,
            height: 1.4,
            fontStyle: muted ? FontStyle.italic : FontStyle.normal,
            color: fromUser
                ? userText
                : (muted
                      ? AppColors.textMutedOf(context)
                      : AppColors.textPrimaryOf(context)),
          ),
        ),
      ),
    );
  }
}
