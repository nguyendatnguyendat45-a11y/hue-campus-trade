import 'package:intl/intl.dart';

class Formatters {
  // Maximum exactly representable by the database's NUMERIC(12, 2) column.
  static const maxVndPrice = 9999999999.99;

  static final _vndPrice = RegExp(
    r'^([0-9]+|[0-9]{1,3}(?:\.[0-9]{3})+|'
    r'[0-9]{1,3}(?:[ \u00a0\u202f][0-9]{3})+)'
    r'(?:,([0-9]{1,2}))?[ \u00a0\u202f]*(?:đ|₫|vnd)?$',
    caseSensitive: false,
  );
  static final _vndCommaGrouping = RegExp(
    r'^([0-9]{1,3}(?:,[0-9]{3})+)'
    r'[ \u00a0\u202f]*(?:đ|₫|vnd)?$',
    caseSensitive: false,
  );

  /// Parse Vietnamese display input without silently accepting broken grouping.
  static double? parseVndPrice(String input) {
    final text = input.trim();
    final match = _vndPrice.firstMatch(text);
    final grouped = match ?? _vndCommaGrouping.firstMatch(text);
    if (grouped == null) return null;

    final whole = grouped.group(1)!.replaceAll(RegExp(r'[^0-9]'), '');
    final fraction = match?.group(2);
    final amount = double.tryParse(fraction == null ? whole : '$whole.$fraction');
    return amount != null && isStorableVndPrice(amount) ? amount : null;
  }

  static bool isStorableVndPrice(double amount) {
    return amount.isFinite &&
        amount >= 0 &&
        amount <= maxVndPrice &&
        (amount * 100).round() / 100 == amount;
  }
  static String formatCurrency(num price) {
    if (price <= 0) {
      return 'Tặng miễn phí';
    }
    final oCcy = NumberFormat('#,##0', 'vi_VN');
    return '${oCcy.format(price)} đ';
  }

  static String formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'Vừa xong';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} phút trước';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} giờ trước';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} ngày trước';
    } else {
      return DateFormat('dd/MM/yyyy').format(dateTime);
    }
  }

  /// Kiểm tra người dùng có đang online không (< threshold phút, mặc định 5 phút)
  static bool isOnline(DateTime? lastSeenAt, {int onlineThresholdMinutes = 5}) {
    if (lastSeenAt == null) return false;
    final difference = DateTime.now().toUtc().difference(lastSeenAt.toUtc());
    return difference.inMinutes < onlineThresholdMinutes && difference.inSeconds >= -60;
  }

  /// Định dạng trạng thái hoạt động: "Đang hoạt động" hoặc "Hoạt động X phút trước", v.v.
  static String formatOnlineStatus(DateTime? lastSeenAt, {int onlineThresholdMinutes = 5}) {
    if (lastSeenAt == null) return 'Chưa có thông tin';

    final now = DateTime.now().toUtc();
    final difference = now.difference(lastSeenAt.toUtc());

    if (difference.inMinutes < onlineThresholdMinutes && difference.inSeconds >= -60) {
      return 'Đang hoạt động';
    } else if (difference.inMinutes < 60) {
      final mins = difference.inMinutes <= 0 ? 1 : difference.inMinutes;
      return 'Hoạt động $mins phút trước';
    } else if (difference.inHours < 24) {
      return 'Hoạt động ${difference.inHours} giờ trước';
    } else if (difference.inDays < 7) {
      return 'Hoạt động ${difference.inDays} ngày trước';
    } else {
      return 'Hoạt động ${DateFormat('dd/MM/yyyy').format(lastSeenAt.toLocal())}';
    }
  }
}
