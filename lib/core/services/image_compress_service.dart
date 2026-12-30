import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';

/// Dịch vụ nén ảnh trước khi tải lên Supabase Storage
/// Giúp tối ưu hóa băng thông, giảm 80-90% dung lượng ảnh chụp từ camera
/// (từ 5-10MB xuống còn ~200-300KB) với độ nét cao 1200px.
class ImageCompressService {
  /// Kích thước cạnh dài tối đa (px)
  static const int defaultMaxWidth = 1200;
  static const int defaultMaxHeight = 1200;

  /// Mức chất lượng nén JPEG (0 - 100)
  static const int defaultQuality = 80;

  /// Nén mảng bytes ảnh với cơ chế fallback an toàn
  /// Nếu nền tảng không hỗ trợ native plugin (như một số môi trường desktop/test),
  /// hàm sẽ tự động trả về bytes gốc để không làm gián đoạn trải nghiệm người dùng.
  static Future<Uint8List> compressImageBytes(
    Uint8List bytes, {
    int minWidth = defaultMaxWidth,
    int minHeight = defaultMaxHeight,
    int quality = defaultQuality,
  }) async {
    // Không nén nếu ảnh đã rất nhẹ (< 150KB)
    if (bytes.lengthInBytes <= 150 * 1024) {
      return bytes;
    }

    try {
      final result = await FlutterImageCompress.compressWithList(
        bytes,
        minWidth: minWidth,
        minHeight: minHeight,
        quality: quality,
        format: CompressFormat.jpeg,
      );

      if (result.isNotEmpty && result.length < bytes.length) {
        final reduction = ((1 - (result.length / bytes.length)) * 100)
            .toStringAsFixed(1);
        debugPrint(
          '[ImageCompress] Nén thành công: '
          '${(bytes.length / 1024).toStringAsFixed(0)}KB -> ${(result.length / 1024).toStringAsFixed(0)}KB '
          '(-$reduction%)',
        );
        return result;
      }
      return bytes;
    } catch (e) {
      debugPrint('[ImageCompress] Fallback về ảnh gốc: $e');
      return bytes;
    }
  }

  /// Định dạng dung lượng byte sang chuỗi thân thiện (ví dụ: 250 KB, 3.4 MB)
  static String formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
