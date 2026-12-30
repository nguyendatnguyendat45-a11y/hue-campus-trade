import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/location_service.dart';
import '../../../core/utils/error_formatter.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../product/models/product.dart';
import '../../profile/models/user_profile.dart';
import '../controllers/chat_controller.dart';
import '../models/message_model.dart';

class ChatMeetingSpot {
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final IconData icon;

  const ChatMeetingSpot({
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    this.icon = Icons.place,
  });
}

class ChatDetailScreen extends ConsumerStatefulWidget {
  final String roomId;
  final ProductModel? product;
  final UserProfile? otherUser;

  const ChatDetailScreen({
    super.key,
    required this.roomId,
    this.product,
    this.otherUser,
  });

  @override
  ConsumerState<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends ConsumerState<ChatDetailScreen> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  int _lastMessageCount = 0;
  bool _isUploadingImage = false;
  bool _showQuickEmojis = false;

  static const List<String> _quickEmojis = [
    '👍',
    '❤️',
    '😊',
    '🙏',
    '📦',
    '🤝',
    '❓',
    '📍',
  ];

  static const List<ChatMeetingSpot> _hueMeetingSpots = [
    ChatMeetingSpot(
      name: 'Căn tin ĐH Khoa học (HUSC)',
      address: '77 Nguyễn Huệ, P. Phú Nhuận, TP. Huế',
      latitude: 16.4589,
      longitude: 107.5936,
      icon: Icons.school,
    ),
    ChatMeetingSpot(
      name: 'Thư viện ĐH Sư phạm',
      address: '34 Lê Lợi, P. Phú Nhuận, TP. Huế',
      latitude: 16.4678,
      longitude: 107.5879,
      icon: Icons.local_library,
    ),
    ChatMeetingSpot(
      name: 'Cổng trường ĐH Ngoại ngữ (Trường Bia)',
      address: '57 Nguyễn Khoa Chiêm, P. An Cựu, TP. Huế',
      latitude: 16.4428,
      longitude: 107.5960,
      icon: Icons.menu_book,
    ),
    ChatMeetingSpot(
      name: 'Giảng đường ĐH Kinh tế (HCE)',
      address: '99 Hồ Đắc Di, P. An Cựu, TP. Huế',
      latitude: 16.4452,
      longitude: 107.5985,
      icon: Icons.business,
    ),
    ChatMeetingSpot(
      name: 'Cổng Bệnh viện ĐH Y - Dược Huế',
      address: '41 & 51 Ngô Quyền, P. Vĩnh Ninh, TP. Huế',
      latitude: 16.4633,
      longitude: 107.5842,
      icon: Icons.local_hospital,
    ),
    ChatMeetingSpot(
      name: 'Khu ký túc xá ĐH Nông Lâm',
      address: '102 Phùng Hưng, P. Thuận Thành, TP. Huế',
      latitude: 16.4789,
      longitude: 107.5755,
      icon: Icons.apartment,
    ),
    ChatMeetingSpot(
      name: 'Nhà thi đấu Khoa GDTC ĐH Huế',
      address: 'Đường Nguyễn Khánh Toàn, TP. Huế',
      latitude: 16.4468,
      longitude: 107.6015,
      icon: Icons.sports_basketball,
    ),
    ChatMeetingSpot(
      name: 'Cầu Tràng Tiền (Bờ Nam - Đường Lê Lợi)',
      address: 'Đầu cầu Tràng Tiền, TP. Huế',
      latitude: 16.4690,
      longitude: 107.5910,
      icon: Icons.wb_twighlight,
    ),
  ];

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (mounted && _scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _sendMessage([String? customText]) async {
    final text = customText ?? _messageController.text;
    if (text.trim().isEmpty) return;

    if (customText == null) {
      _messageController.clear();
    }

    try {
      await ref.read(chatControllerProvider).sendMessage(
            roomId: widget.roomId,
            content: text,
          );
      Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
    } catch (e) {
      if (mounted) {
        if (customText == null && _messageController.text.isEmpty) {
          _messageController.text = text;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(ErrorFormatter.format(e)),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _pickAndSendImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: source);
      if (!mounted || picked == null) return;

      setState(() => _isUploadingImage = true);

      final bytes = await picked.readAsBytes();
      if (!mounted) return;
      await ref.read(chatControllerProvider).sendImageMessage(
            roomId: widget.roomId,
            bytes: bytes,
            originalFileName: picked.name,
          );

      Future.delayed(const Duration(milliseconds: 150), _scrollToBottom);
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
      if (mounted) setState(() => _isUploadingImage = false);
    }
  }

  void _showImageSourcePicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceOf(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: Icon(Icons.camera_alt, color: AppColors.primaryOf(context)),
              title: Text('Chụp ảnh trực tiếp từ máy ảnh',
                  style: TextStyle(color: AppColors.textPrimaryOf(context))),
              onTap: () {
                Navigator.pop(ctx);
                _pickAndSendImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: Icon(Icons.photo_library, color: AppColors.primaryOf(context)),
              title: Text('Chọn ảnh từ thư viện',
                  style: TextStyle(color: AppColors.textPrimaryOf(context))),
              onTap: () {
                Navigator.pop(ctx);
                _pickAndSendImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showAppointmentPicker() {
    String selectedTime = '15 phút nữa';
    ChatMeetingSpot selectedSpot = _hueMeetingSpots.first;
    bool isUsingGps = false;
    double? customLat;
    double? customLng;
    String customSpotName = '';

    final quickTimes = [
      '15 phút nữa',
      '15:30 Chiều nay',
      '17:00 Chiều nay',
      '09:00 Sáng mai',
      '14:00 Chiều mai',
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceOf(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.85,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.borderOf(context),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.calendar_month, color: AppColors.primaryOf(context), size: 22),
                    const SizedBox(width: 8),
                    Text(
                      'Đặt lịch hẹn giao dịch tại Huế',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimaryOf(context),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Chọn địa điểm an toàn và thời gian hẹn gặp để hai bên chủ động',
                  style: TextStyle(fontSize: 12, color: AppColors.textMutedOf(context)),
                ),
                const SizedBox(height: 12),

                // 1. Chọn thời gian hẹn
                Text(
                  '1. Thời gian hẹn gặp',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimaryOf(context)),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: quickTimes.map((t) {
                    final isSel = selectedTime == t;
                    return ChoiceChip(
                      label: Text(t),
                      selected: isSel,
                      showCheckmark: false,
                      selectedColor: AppColors.primaryTintOf(context),
                      backgroundColor: AppColors.surfaceOverlayOf(context),
                      labelStyle: TextStyle(
                        color: isSel ? AppColors.primaryOf(context) : AppColors.textSecondaryOf(context),
                        fontSize: 11.5,
                        fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                      ),
                      onSelected: (val) {
                        if (val) setSheetState(() => selectedTime = t);
                      },
                    );
                  }).toList(),
                ),

                const SizedBox(height: 14),

                // 2. Chọn địa điểm gặp
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '2. Điểm hẹn giao dịch',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      icon: const Icon(Icons.my_location, size: 14),
                      label: const Text('Vị trí GPS của tôi', style: TextStyle(fontSize: 12)),
                      onPressed: () async {
                        final pos = await ref
                            .read(userLocationProvider.notifier)
                            .refreshLocation();
                        if (!mounted) return;
                        if (pos != null) {
                          setSheetState(() {
                            isUsingGps = true;
                            customLat = pos.latitude;
                            customLng = pos.longitude;
                            customSpotName = 'Vị trí hiện tại của tôi (GPS)';
                          });
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Vui lòng cấp quyền định vị GPS để lấy vị trí của bạn'),
                              backgroundColor: AppColors.secondary,
                            ),
                          );
                        }
                      },
                    ),
                  ],
                ),
                if (isUsingGps)
                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.successBg,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFA7F3D0)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle, size: 16, color: AppColors.success),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Đã chọn tọa độ GPS hiện tại của bạn',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.success,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => setSheetState(() => isUsingGps = false),
                          child: const Icon(Icons.close, size: 16, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 6),
                Expanded(
                  child: ListView.separated(
                    itemCount: _hueMeetingSpots.length,
                    separatorBuilder: (context, index) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final spot = _hueMeetingSpots[index];
                      final isSel = !isUsingGps && selectedSpot.name == spot.name;

                      return ListTile(
                        dense: true,
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        selected: isSel,
                        selectedTileColor: AppColors.primaryTintOf(context),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                        leading: Icon(spot.icon,
                            color: isSel
                                ? AppColors.primaryOf(context)
                                : AppColors.textSecondaryOf(context),
                            size: 20),
                        title: Text(
                          spot.name,
                          style: TextStyle(
                            fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                            fontSize: 13,
                            color: isSel
                                ? AppColors.primaryDarkOf(context)
                                : AppColors.textPrimaryOf(context),
                          ),
                        ),
                        subtitle: Text(
                          spot.address,
                          style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondaryOf(context)),
                        ),
                        trailing: isSel
                            ? Icon(Icons.check_circle,
                                size: 18, color: AppColors.primaryOf(context))
                            : null,
                        onTap: () {
                          setSheetState(() {
                            isUsingGps = false;
                            selectedSpot = spot;
                          });
                        },
                      );
                    },
                  ),
                ),

                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: FilledButton.icon(
                    icon: const Icon(Icons.send_rounded, size: 16),
                    label: Text(
                      'Gửi lịch hẹn: $selectedTime',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    onPressed: () async {
                      Navigator.pop(ctx);
                      final spotName = isUsingGps
                          ? customSpotName
                          : '${selectedSpot.name} (${selectedSpot.address})';
                      final lat = isUsingGps ? customLat : selectedSpot.latitude;
                      final lng = isUsingGps ? customLng : selectedSpot.longitude;

                      await ref.read(chatControllerProvider).sendAppointmentMessage(
                            roomId: widget.roomId,
                            spotName: spotName,
                            timeText: selectedTime,
                            latitude: lat,
                            longitude: lng,
                          );
                      Future.delayed(
                          const Duration(milliseconds: 150), _scrollToBottom);
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildMessageItem(MessageModel msg, bool isMe) {
    if (msg.isImageMessage) {
      return Align(
        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.7,
            maxHeight: 280,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.borderOf(context)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment:
                isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Expanded(
                child: CachedNetworkImage(
                  imageUrl: msg.imageUrl,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  placeholder: (context, url) => Container(
                    color: AppColors.surfaceOverlayOf(context),
                    child: const Center(
                        child: CircularProgressIndicator(strokeWidth: 2)),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: AppColors.surfaceOverlayOf(context),
                    child: Icon(Icons.broken_image,
                        size: 36, color: AppColors.textMutedOf(context)),
                  ),
                ),
              ),
              Container(
                color: isMe
                    ? AppColors.primaryOf(context)
                    : AppColors.surfaceOf(context),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                child: Text(
                  Formatters.formatDateTime(msg.createdAt),
                  style: TextStyle(
                    fontSize: 10,
                    color: isMe ? Colors.white70 : AppColors.textMutedOf(context),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Appointment / Lịch hẹn giao dịch
    if (msg.isAppointmentMessage) {
      return Align(
        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.82,
          ),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isMe ? AppColors.primaryDark : const Color(0xFFF0FDF4),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isMe ? AppColors.primaryLight : const Color(0xFFBBF7D0),
              width: 1.2,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.event_available_rounded,
                    size: 16,
                    color: isMe ? Colors.white : AppColors.success,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'LỊCH HẸN GIAO DỊCH',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: isMe ? Colors.white70 : AppColors.success,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '⏰ ${msg.appointmentTime}',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  color: isMe ? Colors.white : AppColors.textPrimaryOf(context),
                ),
              ),
              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.location_on,
                    size: 14,
                    color: isMe ? Colors.white70 : AppColors.primaryOf(context),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      msg.appointmentSpot,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: isMe
                            ? Colors.white70
                            : AppColors.textSecondaryOf(context),
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: isMe ? Colors.white : AppColors.primaryOf(context),
                  side: BorderSide(
                    color: isMe ? Colors.white60 : AppColors.primaryOf(context),
                  ),
                  visualDensity: VisualDensity.compact,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                ),
                icon: const Icon(Icons.map, size: 14),
                label: const Text('Mở chỉ đường trên Google Maps',
                    style: TextStyle(fontSize: 12)),
                onPressed: () {
                  LocationService.openGoogleMaps(
                    latitude: msg.appointmentLatitude,
                    longitude: msg.appointmentLongitude,
                    locationName: msg.appointmentSpot,
                  );
                },
              ),
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.bottomRight,
                child: Text(
                  Formatters.formatDateTime(msg.createdAt),
                  style: TextStyle(
                    fontSize: 10,
                    color: isMe ? Colors.white60 : AppColors.textMutedOf(context),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (msg.isLocationMessage) {
      return Align(
        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.8,
          ),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isMe ? AppColors.primaryDark : AppColors.primaryTintOf(context),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.primaryLightOf(context), width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.location_on,
                    size: 16,
                    color: isMe ? Colors.white : AppColors.primaryOf(context),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'ĐIỂM HẸN GIAO DỊCH (ĐH HUẾ)',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: isMe ? Colors.white70 : AppColors.primaryDarkOf(context),
                      letterSpacing: 0.4,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                msg.locationTitle,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: isMe ? Colors.white : AppColors.textPrimaryOf(context),
                ),
              ),
              if (msg.locationAddress.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  msg.locationAddress,
                  style: TextStyle(
                    fontSize: 12,
                    color: isMe
                        ? Colors.white70
                        : AppColors.textSecondaryOf(context),
                  ),
                ),
              ],
              const SizedBox(height: 8),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: isMe ? Colors.white : AppColors.primaryOf(context),
                  side: BorderSide(
                    color: isMe ? Colors.white60 : AppColors.primaryOf(context),
                  ),
                  visualDensity: VisualDensity.compact,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                ),
                icon: const Icon(Icons.map, size: 13),
                label: const Text('Xem Google Maps',
                    style: TextStyle(fontSize: 11.5)),
                onPressed: () {
                  LocationService.openGoogleMaps(
                    locationName: '${msg.locationTitle}, ${msg.locationAddress}',
                  );
                },
              ),
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.bottomRight,
                child: Text(
                  Formatters.formatDateTime(msg.createdAt),
                  style: TextStyle(
                    fontSize: 10,
                    color: isMe ? Colors.white60 : AppColors.textMutedOf(context),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Normal Text Message
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isMe
              ? AppColors.primaryOf(context)
              : AppColors.surfaceOf(context),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(14),
            topRight: const Radius.circular(14),
            bottomLeft: Radius.circular(isMe ? 14 : 3),
            bottomRight: Radius.circular(isMe ? 3 : 14),
          ),
          border: isMe
              ? null
              : Border.all(color: AppColors.borderOf(context), width: 1),
        ),
        child: Column(
          crossAxisAlignment:
              isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(
              msg.content,
              style: TextStyle(
                color: isMe ? Colors.white : AppColors.textPrimaryOf(context),
                fontSize: 14,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              Formatters.formatDateTime(msg.createdAt),
              style: TextStyle(
                color: isMe ? Colors.white70 : AppColors.textMutedOf(context),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = ref.watch(supabaseClientProvider).auth.currentUser?.id;
    final messagesAsync = ref.watch(messagesStreamProvider(widget.roomId));

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: AppColors.primaryTintOf(context),
                  child: Icon(Icons.person_outline,
                      color: AppColors.primaryOf(context), size: 20),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: widget.otherUser?.isOnline == true
                          ? const Color(0xFF10B981)
                          : const Color(0xFF9CA3AF),
                      border: Border.all(
                        color: Theme.of(context).appBarTheme.backgroundColor ?? AppColors.surfaceOf(context),
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          widget.otherUser?.fullName ?? 'Sinh viên trao đổi',
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (widget.otherUser?.isStudentVerified == true) ...[
                        const SizedBox(width: 4),
                        const Tooltip(
                          message: 'Sinh viên đã xác thực thuộc ĐH Huế',
                          child: Icon(Icons.verified, size: 14, color: AppColors.primary),
                        ),
                      ],
                    ],
                  ),
                  Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: widget.otherUser?.isOnline == true
                              ? const Color(0xFF10B981)
                              : const Color(0xFF9CA3AF),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          widget.otherUser != null
                              ? '${widget.otherUser!.onlineStatusText} • ${widget.otherUser!.university}'
                              : 'Đại học Huế',
                          style: TextStyle(
                            fontSize: 11,
                            color: widget.otherUser?.isOnline == true
                                ? const Color(0xFF059669)
                                : AppColors.textSecondary,
                            fontWeight: widget.otherUser?.isOnline == true
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: ResponsiveCenterBox(
        maxWidth: 850,
        child: Column(
          children: [
            // Pinned Product Banner
            if (widget.product != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.surfaceOf(context),
                  border: Border(
                      bottom: BorderSide(
                          color: AppColors.borderOf(context), width: 1)),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: widget.product!.images.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: widget.product!.images.first,
                              width: 44,
                              height: 44,
                              fit: BoxFit.cover,
                            )
                          : Container(
                              width: 44,
                              height: 44,
                              color: AppColors.borderSubtleOf(context),
                              child: Icon(Icons.image,
                                  size: 24, color: AppColors.textMutedOf(context)),
                            ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.product!.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              color: AppColors.textPrimaryOf(context),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.product!.isFree
                                ? 'Tặng 0đ'
                                : Formatters.formatCurrency(widget.product!.price),
                            style: TextStyle(
                              color: widget.product!.isFree
                                  ? AppColors.success
                                  : AppColors.primary,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

            // Messages Stream List
            Expanded(
              child: messagesAsync.when(
                data: (messages) {
                  if (messages.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceOverlayOf(context),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.chat_bubble_outline,
                                  size: 36, color: AppColors.textMutedOf(context)),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Bắt đầu cuộc trò chuyện với bạn học!',
                              style: TextStyle(
                                  color: AppColors.textSecondaryOf(context), fontSize: 13),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Bạn có thể gửi ảnh kiểm tra đồ dùng hoặc đặt lịch hẹn gặp an toàn.',
                              style: TextStyle(
                                  color: AppColors.textMutedOf(context), fontSize: 11.5),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  if (messages.length != _lastMessageCount) {
                    _lastMessageCount = messages.length;
                    WidgetsBinding.instance
                        .addPostFrameCallback((_) => _scrollToBottom());
                  }

                  return ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final msg = messages[index];
                      final isMe = msg.senderId == currentUserId;
                      return _buildMessageItem(msg, isMe);
                    },
                  );
                },
                loading: () => const Center(
                  child: CircularProgressIndicator(
                      color: AppColors.primary, strokeWidth: 2),
                ),
                error: (err, stack) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      ErrorFormatter.format(err),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                ),
              ),
            ),

            if (_isUploadingImage)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
                color: AppColors.primaryTintOf(context),
                child: Row(
                  children: [
                    SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.primaryOf(context),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Đang nén và gửi ảnh...',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.primaryDarkOf(context),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

            // Quick Emojis Row
            if (_showQuickEmojis)
              Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                color: AppColors.surfaceOf(context),
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _quickEmojis.length,
                  itemBuilder: (context, index) {
                    final emoji = _quickEmojis[index];
                    return GestureDetector(
                      onTap: () {
                        _sendMessage(emoji);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 8),
                        child: Text(emoji, style: const TextStyle(fontSize: 20)),
                      ),
                    );
                  },
                ),
              ),

            // Input Bar & Action Buttons
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.surfaceOf(context),
                border: Border(
                    top: BorderSide(
                        color: AppColors.borderOf(context), width: 1)),
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    // Emoji button
                    IconButton(
                      icon: Icon(
                        _showQuickEmojis
                            ? Icons.keyboard_alt_outlined
                            : Icons.sentiment_satisfied_alt_outlined,
                        color: _showQuickEmojis
                            ? AppColors.primary
                            : AppColors.textSecondary,
                        size: 22,
                      ),
                      tooltip: 'Icon & Cảm xúc nhanh',
                      onPressed: () {
                        setState(() => _showQuickEmojis = !_showQuickEmojis);
                      },
                    ),

                    // Image Send Button
                    IconButton(
                      icon: const Icon(Icons.add_photo_alternate_outlined,
                          color: AppColors.textSecondary, size: 22),
                      tooltip: 'Gửi ảnh tình trạng món đồ',
                      onPressed: _isUploadingImage ? null : _showImageSourcePicker,
                    ),

                    // Appointment / Location Button
                    IconButton(
                      icon: const Icon(Icons.calendar_month_outlined,
                          color: AppColors.primary, size: 22),
                      tooltip: 'Đặt lịch hẹn giao dịch tại Huế',
                      onPressed: _showAppointmentPicker,
                    ),

                    const SizedBox(width: 4),

                    // Text Input
                    Expanded(
                      child: TextField(
                        controller: _messageController,
                        textInputAction: TextInputAction.send,
                        decoration: InputDecoration(
                          hintText: 'Nhập tin nhắn trao đổi...',
                          filled: true,
                          fillColor: AppColors.surfaceOverlayOf(context),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide(
                                color: AppColors.borderSubtleOf(context), width: 1),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide(
                                color: AppColors.borderSubtleOf(context), width: 1),
                          ),
                        ),
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),

                    const SizedBox(width: 6),

                    // Send Button
                    CircleAvatar(
                      backgroundColor: AppColors.primary,
                      radius: 19,
                      child: IconButton(
                        icon: const Icon(Icons.send_rounded,
                            color: Colors.white, size: 17),
                        onPressed: () => _sendMessage(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
