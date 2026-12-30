import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/services/location_service.dart';
import '../../../core/utils/error_formatter.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/product_image.dart';
import '../../auth/controllers/auth_controller.dart';
import '../controllers/product_controller.dart';
import '../models/product.dart';
import '../views/product_detail_screen.dart';

/// Thẻ sản phẩm theo phong cách Canon Việt Nam / CameraHub:
/// Khung ảnh nền xám lạnh (#F3F4F6) bo góc mềm mại, thông tin sạch sẽ tối giản, giá đỏ đậm.
class ProductCard extends ConsumerWidget {
  final ProductModel product;

  const ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasImage = product.images.isNotEmpty;
    final isDark = AppColors.isDark(context);
    final isSaved = ref.watch(savedProductIdsProvider).contains(product.id);
    final userPos = ref.watch(userLocationProvider);
    final distanceMeters = LocationService.calculateDistance(
      lat1: userPos?.latitude,
      lon1: userPos?.longitude,
      lat2: product.latitude,
      lon2: product.longitude,
    );
    final distanceText = LocationService.formatDistance(distanceMeters);
    final stageBg = isDark ? const Color(0xFF1A1A20) : const Color(0xFFF3F4F6);

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ProductDetailScreen(product: product),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Khung ảnh sản phẩm bo góc mềm trên nền xám nhạt kiểu Canon
            Container(
              decoration: BoxDecoration(
                color: stageBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: product.isSos
                      ? const Color(0xFFEF4444)
                      : (isDark
                            ? AppColorsDark.borderSubtle
                            : const Color(0xFFECEEF2)),
                  width: product.isSos ? 1.5 : 1,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: AspectRatio(
                aspectRatio: 1.05,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: hasImage
                          ? Hero(
                              tag: 'product-image-${product.id}',
                              child: AppProductImage(
                                imageUrl: product.images.first,
                                fit: BoxFit.cover,
                                backgroundColor: stageBg,
                              ),
                            )
                          : Container(
                              color: stageBg,
                              child: Icon(
                                Icons.photo_camera_outlined,
                                color: AppColors.textMutedOf(context),
                                size: 32,
                              ),
                            ),
                    ),
                    ..._buildStatusBadge(),
                    // Nút Yêu thích nhanh 1-chạm
                    Positioned(
                      bottom: 8,
                      right: 8,
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () => _toggleSaved(context, ref),
                          child: Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(
                                      0xFF26262C,
                                    ).withValues(alpha: 0.92)
                                  : Colors.white.withValues(alpha: 0.94),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(
                                    alpha: isDark ? 0.35 : 0.12,
                                  ),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Icon(
                              isSaved ? Icons.favorite : Icons.favorite_border,
                              size: 18,
                              color: isSaved
                                  ? AppColors.primaryOf(context)
                                  : AppColors.textSecondaryOf(context),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Thông tin sản phẩm tối giản bên dưới khung ảnh
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 10, 4, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13.5,
                      color: AppColors.textPrimaryOf(context),
                      height: 1.3,
                      letterSpacing: -0.1,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    product.isFree
                        ? 'Tặng 0đ'
                        : Formatters.formatCurrency(product.price),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: product.isFree
                          ? AppColors.successOf(context)
                          : AppColors.priceOf(context),
                      fontWeight: FontWeight.w700,
                      fontSize: 15.5,
                      letterSpacing: -0.2,
                    ),
                  ),
                  if (product.seller?.university != null &&
                      product.seller!.university.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    _buildUniversityTag(context),
                  ],
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 13.5,
                        color: distanceText.isNotEmpty
                            ? AppColors.primaryOf(context)
                            : AppColors.textMutedOf(context),
                      ),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          distanceText.isNotEmpty
                              ? '$distanceText • ${product.locationName ?? "Huế"}'
                              : (product.locationName ?? 'Giao dịch trực tiếp'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: distanceText.isNotEmpty
                                ? AppColors.primaryDarkOf(context)
                                : AppColors.textMutedOf(context),
                            fontWeight: distanceText.isNotEmpty
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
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
    );
  }

  /// Nhãn trường (giống nhãn "Giảm 60k" trên Oreka): nền cam nhạt, chữ cam đậm.
  Widget _buildUniversityTag(BuildContext context) {
    final university = product.seller!.university
        .replaceAll('Trường ', '')
        .replaceAll('Đại học ', 'ĐH ');
    final verified = product.seller?.isStudentVerified == true;

    return Row(
      children: [
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
            decoration: BoxDecoration(
              color: AppColors.primaryTintOf(context),
              borderRadius: BorderRadius.circular(3),
              border: Border.all(
                color: AppColors.primaryLightOf(context),
                width: 0.8,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (verified) ...[
                  Icon(
                    Icons.verified,
                    size: 11,
                    color: AppColors.primaryOf(context),
                  ),
                  const SizedBox(width: 3),
                ],
                Flexible(
                  child: Text(
                    university,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.primaryDarkOf(context),
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Huy hiệu trạng thái / loại tin ở góc trên-trái ảnh.
  List<Widget> _buildStatusBadge() {
    Widget? badge;

    if (product.status == 'sold') {
      badge = _badge(
        label: 'ĐÃ BÁN',
        color: Colors.black.withValues(alpha: 0.75),
        fontSize: 10,
      );
    } else if (product.status == 'reserved') {
      badge = _badge(
        label: 'ĐANG GIỮ CHỖ',
        color: const Color(0xFFD97706).withValues(alpha: 0.9),
        fontSize: 9.5,
      );
    } else if (product.isSos) {
      badge = _badge(
        label: 'SOS CẦU CỨU',
        color: const Color(0xFFDC2626),
        icon: Icons.emergency_rounded,
        shadow: true,
      );
    } else if (product.isBuy) {
      badge = _badge(
        label: 'CẦN TÌM',
        color: const Color(0xFFD97706),
        icon: Icons.search_rounded,
      );
    } else if (product.isLostFound) {
      badge = _badge(
        label: 'TÌM ĐỒ RƠI',
        color: const Color(0xFF0F766E),
        icon: Icons.campaign_rounded,
      );
    } else if (product.isGiveaway) {
      badge = _badge(
        label: 'TẶNG 0đ',
        color: const Color(0xFF059669),
        icon: Icons.volunteer_activism,
      );
    }

    if (badge == null) return const [];
    return [Positioned(top: 8, left: 8, child: badge)];
  }

  Widget _badge({
    required String label,
    required Color color,
    IconData? icon,
    double fontSize = 9.5,
    bool shadow = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
        boxShadow: shadow
            ? [
                BoxShadow(
                  color: color.withValues(alpha: 0.4),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ]
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, color: Colors.white, size: 12),
            const SizedBox(width: 3),
          ],
          Text(
            label,
            style: TextStyle(
              color: Colors.white,
              fontSize: fontSize,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _toggleSaved(BuildContext context, WidgetRef ref) async {
    final currentUserId = ref.read(currentUserIdProvider);
    if (currentUserId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng đăng nhập để lưu tin đăng!'),
          backgroundColor: AppColors.secondary,
        ),
      );
      return;
    }

    try {
      final isNowSaved = await ref
          .read(savedProductIdsProvider.notifier)
          .toggle(product.id);
      ref.invalidate(savedProductsProvider);

      if (context.mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            duration: const Duration(seconds: 1),
            content: Text(
              isNowSaved
                  ? 'Đã thêm "${product.title}" vào yêu thích'
                  : 'Đã bỏ khỏi yêu thích!',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            backgroundColor: AppColors.primary,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(ErrorFormatter.format(e)),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }
}
