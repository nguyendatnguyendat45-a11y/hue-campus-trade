import '../../../core/constants/hue_universities.dart';
import '../../../core/utils/formatters.dart';

class UserProfile {
  final String id;
  final String fullName;
  final String? studentId;
  final String university;
  final String? avatarUrl;
  final String? phone;
  final double ratingAvg;
  final String role; // 'student' or 'admin'
  final bool isBanned;
  final String? bannedReason;
  final DateTime? createdAt;
  final bool isVerified;
  final String verificationStatus; // 'none', 'pending', 'approved', 'rejected'
  final String? verificationNote;
  final String? studentCardUrl;
  final DateTime? lastSeenAt;

  UserProfile({
    required this.id,
    required this.fullName,
    this.studentId,
    required this.university,
    this.avatarUrl,
    this.phone,
    this.ratingAvg = 5.0,
    this.role = 'student',
    this.isBanned = false,
    this.bannedReason,
    this.createdAt,
    this.isVerified = false,
    this.verificationStatus = 'none',
    this.verificationNote,
    this.studentCardUrl,
    this.lastSeenAt,
  });

  bool get isAdmin => role == 'admin';

  /// Huy hiệu sinh viên Đại học Huế đã xác thực
  bool get isStudentVerified => isVerified;

  /// Đang chờ Admin duyệt thẻ sinh viên
  bool get isVerificationPending => !isVerified && verificationStatus == 'pending';

  /// Yêu cầu xác thực bị Admin từ chối
  bool get isVerificationRejected => !isVerified && verificationStatus == 'rejected';

  /// Trạng thái người dùng đang trực tuyến (hoạt động trong vòng 5 phút)
  bool get isOnline => Formatters.isOnline(lastSeenAt);

  /// Chuỗi hiển thị trạng thái hoạt động trực tuyến / ngoại tuyến
  String get onlineStatusText => Formatters.formatOnlineStatus(lastSeenAt);

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    // Tự động kiểm tra xác thực: nếu có cờ is_verified = true hoặc email thuộc Hue University
    final rawEmail = json['email'] as String?;
    final emailVerified = rawEmail != null && HueUniversity.isValidHueEmail(rawEmail);
    final isExplicitlyVerified = json['is_verified'] as bool? ?? false;
    final computedIsVerified = isExplicitlyVerified || emailVerified;
    final studentCardUrl = json['student_card_url'] as String?;
    final rawStatus = (json['verification_status'] as String?)?.trim();
    final verificationStatus = (rawStatus != null && rawStatus.isNotEmpty)
        ? rawStatus
        : (computedIsVerified
            ? 'approved'
            : (studentCardUrl != null && studentCardUrl.isNotEmpty)
                ? 'pending'
                : 'none');

    return UserProfile(
      id: json['id'] as String,
      fullName: json['full_name'] as String? ?? 'Sinh viên',
      studentId: json['student_id'] as String?,
      university: json['university'] as String? ?? '',
      avatarUrl: json['avatar_url'] as String?,
      phone: json['phone'] as String?,
      ratingAvg: (json['rating_avg'] as num?)?.toDouble() ?? 5.0,
      role: json['role'] as String? ?? 'student',
      isBanned: json['is_banned'] as bool? ?? false,
      bannedReason: json['banned_reason'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      isVerified: computedIsVerified,
      verificationStatus: verificationStatus,
      verificationNote: json['verification_note'] as String?,
      studentCardUrl: studentCardUrl,
      lastSeenAt: json['last_seen_at'] != null
          ? DateTime.tryParse(json['last_seen_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'student_id': studentId,
      'university': university,
      'avatar_url': avatarUrl,
      'phone': phone,
      'rating_avg': ratingAvg,
      'role': role,
      'is_banned': isBanned,
      'banned_reason': bannedReason,
      'is_verified': isVerified,
      'verification_status': verificationStatus,
      'verification_note': verificationNote,
      'student_card_url': studentCardUrl,
      'last_seen_at': lastSeenAt?.toIso8601String(),
    };
  }
}
