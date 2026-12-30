import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Lớp tiện ích chuyển đổi toàn bộ thông báo lỗi hệ thống / Supabase / mạng sang tiếng Việt thân thiện.
class ErrorFormatter {
  const ErrorFormatter._();

  /// Chuyển đổi bất kỳ ngoại lệ (Exception / Error / String) thành thông báo tiếng Việt dễ hiểu.
  static String format(dynamic error) {
    if (error == null) {
      return 'Hệ thống đang gặp sự cố tạm thời, vui lòng thử lại sau ít phút!';
    }

    final rawMessage = _extractMessage(error).trim();
    final lower = rawMessage.toLowerCase();

    // 1. Kiểm tra lỗi mạng / kết nối trước (vì có thể lồng trong exception tiếng Việt)
    if (error is SocketException ||
        lower.contains('socketexception') ||
        lower.contains('failed host lookup') ||
        lower.contains('connection refused') ||
        lower.contains('connection reset') ||
        lower.contains('connection timed out') ||
        lower.contains('clientexception') ||
        lower.contains('network error') ||
        lower.contains('network is unreachable')) {
      return 'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại kết nối mạng!';
    }

    // 2. Lỗi đăng nhập sai thông tin
    if (lower.contains('invalid login credentials') ||
        lower.contains('invalid_grant') ||
        lower.contains('invalid credentials') ||
        lower.contains('invalid username or password')) {
      return 'Tài khoản hoặc mật khẩu không chính xác. Vui lòng kiểm tra lại!';
    }

    // 3. Email chưa xác nhận
    if (lower.contains('email not confirmed')) {
      return 'Email chưa được xác thực. Vui lòng kiểm tra hộp thư của bạn!';
    }

    // 4. Lỗi đánh giá trùng lặp hoặc đăng ký trùng lặp tài khoản / email / MSSV
    if (lower.contains('unique_reviewer_product')) {
      return 'Bạn đã đánh giá sản phẩm này rồi!';
    }
    if (lower.contains('user already registered') ||
        lower.contains('email already in use') ||
        lower.contains('already been registered') ||
        lower.contains('duplicate key') ||
        lower.contains('profiles_student_id_key') ||
        lower.contains('unique constraint')) {
      return 'Email hoặc Mã số sinh viên này đã được đăng ký tài khoản!';
    }

    // 5. Giới hạn tần suất gọi API (Rate limit)
    if (lower.contains('rate limit') ||
        lower.contains('over_email_send_rate_limit') ||
        lower.contains('too many requests') ||
        lower.contains('429')) {
      return 'Bạn đã thao tác quá nhiều lần liên tiếp. Vui lòng thử lại sau ít phút!';
    }

    // 6. Mật khẩu không đủ tiêu chuẩn
    if (lower.contains('password should be at least') ||
        lower.contains('weak password') ||
        lower.contains('password is too short')) {
      return 'Mật khẩu phải có độ dài tối thiểu 6 ký tự!';
    }

    // 7. Lỗi mã xác nhận (Token / OTP)
    if (lower.contains('token has expired') ||
        lower.contains('otp has expired') ||
        lower.contains('token expired')) {
      return 'Mã xác nhận đã hết hạn. Vui lòng yêu cầu gửi lại mã mới!';
    }
    if (lower.contains('invalid token') ||
        lower.contains('token is invalid') ||
        lower.contains('otp is invalid') ||
        lower.contains('invalid otp') ||
        lower.contains('token not found')) {
      return 'Mã xác nhận không chính xác hoặc không hợp lệ. Vui lòng kiểm tra lại!';
    }
    if (lower.contains('user not found') ||
        lower.contains('user with this email not found')) {
      return 'Không tìm thấy tài khoản tương ứng với thông tin này!';
    }

    // 8. Lỗi phiên đăng nhập hết hạn / không có quyền
    if (lower.contains('jwt expired') ||
        lower.contains('session expired') ||
        lower.contains('not authorized') ||
        lower.contains('unauthorized')) {
      return 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại!';
    }

    // 9. Lỗi ràng buộc cơ sở dữ liệu (Khóa ngoại, trường bắt buộc)
    if (lower.contains('foreign key') ||
        lower.contains('violates foreign key constraint') ||
        lower.contains('fkey')) {
      return 'Dữ liệu liên quan không tồn tại hoặc đã bị gỡ bỏ!';
    }
    if (lower.contains('not-null constraint') ||
        lower.contains('null value in column')) {
      return 'Vui lòng điền đầy đủ các thông tin bắt buộc!';
    }

    // 10. Lỗi quyền truy cập RLS (Row-Level Security)
    if (lower.contains('permission denied') ||
        lower.contains('violates row-level security policy') ||
        lower.contains('row-level security')) {
      return 'Bạn không có quyền thực hiện thao tác này!';
    }

    // 11. Lỗi tải file hoặc hình ảnh
    if (lower.contains('upload') ||
        lower.contains('bucket not found') ||
        lower.contains('storage error') ||
        lower.contains('payload too large') ||
        lower.contains('file size')) {
      return 'Tải hình ảnh lên thất bại. Vui lòng chọn ảnh dung lượng nhẹ hơn và thử lại!';
    }

    // 12. Nếu thông báo là tiếng Việt thân thiện ta tự định nghĩa (và không chứa mã lỗi kỹ thuật)
    if (_isCleanVietnamese(rawMessage)) {
      return rawMessage;
    }

    // 13. Mặc định đối với tất cả lỗi lạ, ngoại ngữ hoặc lỗi hệ thống không lường trước
    return 'Hệ thống đang gặp sự cố tạm thời, vui lòng thử lại sau ít phút!';
  }

  /// Trích xuất thông điệp từ exception
  static String _extractMessage(dynamic error) {
    if (error is AuthException) {
      return error.message;
    }
    if (error is PostgrestException) {
      return error.message;
    }
    if (error is StorageException) {
      return error.message;
    }
    final str = error.toString();
    if (str.startsWith('Exception: ')) {
      return str.substring('Exception: '.length);
    }
    return str;
  }

  /// Kiểm tra chuỗi có phải tiếng Việt tự nhiên và không chứa rác kỹ thuật
  static bool _isCleanVietnamese(String text) {
    final lower = text.toLowerCase();
    // Nếu có chứa từ khóa kỹ thuật thì không coi là thông báo thân thiện
    if (lower.contains('exception') ||
        lower.contains('postgrest') ||
        lower.contains('socket') ||
        lower.contains('error code') ||
        lower.contains('pgerror') ||
        lower.contains('sqlstate') ||
        lower.contains('stack trace') ||
        lower.contains('null check operator')) {
      return false;
    }

    final vietnamesePattern = RegExp(
      r'[àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ'
      r'ÀÁẠẢÃÂẦẤẬẨẪĂẰẮẶẲẴÈÉẸẺẼÊỀẾỆỂỄÌÍỊỈĨÒÓỌỎÕÔỒỐỘỔỖƠỜỚỢỞỠÙÚỤỦŨƯỪỨỰỬỮỲÝỴỶỸĐ]',
    );
    return vietnamesePattern.hasMatch(text);
  }
}
