class MessageModel {
  final String id;
  final String roomId;
  final String senderId;
  final String content;
  final bool isRead;
  final DateTime createdAt;

  MessageModel({
    required this.id,
    required this.roomId,
    required this.senderId,
    required this.content,
    this.isRead = false,
    required this.createdAt,
  });

  /// Kiểm tra tin nhắn dạng hình ảnh
  bool get isImageMessage =>
      content.startsWith('[IMAGE]:') ||
      (content.startsWith('http') &&
          (content.endsWith('.jpg') ||
              content.endsWith('.jpeg') ||
              content.endsWith('.png') ||
              content.endsWith('.webp')));

  String get imageUrl =>
      content.startsWith('[IMAGE]:') ? content.replaceFirst('[IMAGE]:', '') : content;

  /// Kiểm tra tin nhắn hẹn địa điểm giao dịch đơn giản
  bool get isLocationMessage => content.startsWith('[LOCATION]:');

  String get locationTitle {
    if (!isLocationMessage) return '';
    final raw = content.replaceFirst('[LOCATION]:', '').trim();
    if (raw.contains(' - ')) {
      return raw.split(' - ').first;
    }
    return raw;
  }

  String get locationAddress {
    if (!isLocationMessage) return '';
    final raw = content.replaceFirst('[LOCATION]:', '').trim();
    if (raw.contains(' - ')) {
      final parts = raw.split(' - ');
      return parts.sublist(1).join(' - ');
    }
    return '';
  }

  /// Kiểm tra tin nhắn đặt lịch hẹn giờ giao dịch cụ thể
  bool get isAppointmentMessage => content.startsWith('[APPOINTMENT]:');

  String get appointmentSpot {
    if (!isAppointmentMessage) return '';
    final raw = content.replaceFirst('[APPOINTMENT]:', '');
    final parts = raw.split('|');
    for (final part in parts) {
      if (part.startsWith('spot:')) {
        return part.replaceFirst('spot:', '').trim();
      }
    }
    return '';
  }

  String get appointmentTime {
    if (!isAppointmentMessage) return '';
    final raw = content.replaceFirst('[APPOINTMENT]:', '');
    final parts = raw.split('|');
    for (final part in parts) {
      if (part.startsWith('time:')) {
        return part.replaceFirst('time:', '').trim();
      }
    }
    return '';
  }

  double? get appointmentLatitude {
    if (!isAppointmentMessage) return null;
    final raw = content.replaceFirst('[APPOINTMENT]:', '');
    final parts = raw.split('|');
    for (final part in parts) {
      if (part.startsWith('lat:')) {
        return double.tryParse(part.replaceFirst('lat:', '').trim());
      }
    }
    return null;
  }

  double? get appointmentLongitude {
    if (!isAppointmentMessage) return null;
    final raw = content.replaceFirst('[APPOINTMENT]:', '');
    final parts = raw.split('|');
    for (final part in parts) {
      if (part.startsWith('lng:')) {
        return double.tryParse(part.replaceFirst('lng:', '').trim());
      }
    }
    return null;
  }

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'] as String,
      roomId: json['room_id'] as String,
      senderId: json['sender_id'] as String,
      content: json['content'] as String? ?? '',
      isRead: json['is_read'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'room_id': roomId,
      'sender_id': senderId,
      'content': content,
      'is_read': isRead,
    };
  }
}
