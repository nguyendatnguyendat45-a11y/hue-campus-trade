import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Hiển thị ảnh sản phẩm thông minh:
/// - Hỗ trợ ảnh cục bộ (`assets/...`)
/// - Hỗ trợ URL mạng (`http://`, `https://`) từ Supabase Storage
/// - Tự hiển thị placeholder sạch sẽ nếu đường dẫn rỗng hoặc không hợp lệ
class AppProductImage extends StatelessWidget {
  final String imageUrl;
  final BoxFit fit;
  final double? width;
  final double? height;
  final double iconSize;
  final Color? backgroundColor;

  const AppProductImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.iconSize = 32,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final trimmed = imageUrl.trim();
    final isDark = AppColors.isDark(context);
    final bg =
        backgroundColor ??
        (isDark ? const Color(0xFF1A1A20) : const Color(0xFFF3F4F6));

    Widget placeholder() => Container(
      width: width,
      height: height,
      color: bg,
      child: Center(
        child: Icon(
          Icons.photo_camera_outlined,
          color: AppColors.textMutedOf(context),
          size: iconSize,
        ),
      ),
    );

    if (trimmed.isEmpty) return placeholder();

    if (trimmed.startsWith('assets/')) {
      return Image.asset(
        trimmed,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => placeholder(),
      );
    }

    if (!trimmed.startsWith('http://') && !trimmed.startsWith('https://')) {
      return placeholder();
    }

    return CachedNetworkImage(
      imageUrl: trimmed,
      width: width,
      height: height,
      fit: fit,
      placeholder: (context, url) => Container(
        width: width,
        height: height,
        color: bg,
        child: const Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      ),
      errorWidget: (context, url, error) => placeholder(),
    );
  }
}
