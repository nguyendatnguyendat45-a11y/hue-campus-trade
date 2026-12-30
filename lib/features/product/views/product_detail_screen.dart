import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/services/location_service.dart';
import '../../../core/widgets/product_image.dart';
import '../../../core/utils/error_formatter.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../cart/controllers/cart_controller.dart';
import '../../cart/views/cart_screen.dart';
import '../../chat/controllers/chat_controller.dart';
import '../../chat/views/chat_detail_screen.dart';
import '../../profile/models/user_profile.dart';
import '../controllers/product_controller.dart';
import '../models/product.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  final ProductModel product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  int _currentImageIndex = 0;
  bool _isStartingChat = false;

  Future<void> _handleStartChat() async {
    final product = widget.product;
    final currentUserId = ref.read(currentUserIdProvider);

    if (currentUserId == product.sellerId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đây là sản phẩm do bạn đăng bán!'),
          backgroundColor: AppColors.secondary,
        ),
      );
      return;
    }

    setState(() => _isStartingChat = true);
    try {
      final roomId = await ref
          .read(chatControllerProvider)
          .getOrCreateChatRoom(
            productId: product.id,
            sellerId: product.sellerId,
          );

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ChatDetailScreen(
              roomId: roomId,
              product: product,
              otherUser: product.seller,
            ),
          ),
        );
      }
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
      if (mounted) setState(() => _isStartingChat = false);
    }
  }

  bool _canTransact(ProductModel product) {
    final currentUserId = ref.read(currentUserIdProvider);
    if (currentUserId == product.sellerId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đây là sản phẩm do bạn đăng bán!'),
          backgroundColor: AppColors.secondary,
        ),
      );
      return false;
    }
    if (product.status == 'sold') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sản phẩm này đã được bán!'),
          backgroundColor: AppColors.secondary,
        ),
      );
      return false;
    }
    return true;
  }

  Future<void> _handleAddToCart() async {
    final product = widget.product;
    if (!_canTransact(product)) return;

    await ref.read(cartItemsProvider.notifier).addItem(product.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã thêm "${product.title}" vào giỏ hàng!'),
        backgroundColor: AppColors.success,
        action: SnackBarAction(
          label: 'Xem giỏ',
          textColor: Colors.white,
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CartScreen()),
            );
          },
        ),
      ),
    );
  }

  Future<void> _handleBuyNow() async {
    final product = widget.product;
    if (!_canTransact(product)) return;

    await showOrderCheckoutSheet(
      context: context,
      ref: ref,
      items: [
        CartProductItem(
          entry: CartEntry(productId: product.id, quantity: 1),
          product: product,
        ),
      ],
    );
  }

  bool _isTogglingSave = false;

  Future<void> _handleShare(ProductModel product) async {
    final priceText = product.isFree
        ? 'Tặng 0đ'
        : Formatters.formatCurrency(product.price);
    final uni = product.seller?.university ?? 'Đại học Huế';
    final text =
        '${product.title} - $priceText\nĐịa điểm: ${product.locationName ?? "Khuôn viên trường"} ($uni)\nXem trên CampusTrade ĐH Huế';
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã sao chép thông tin sản phẩm để chia sẻ!'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  Future<void> _handleToggleSave(ProductModel product) async {
    if (_isTogglingSave) return;
    setState(() => _isTogglingSave = true);
    try {
      final isNowSaved = await ref
          .read(savedProductIdsProvider.notifier)
          .toggle(product.id);
      ref.invalidate(savedProductsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isNowSaved
                  ? 'Đã thêm vào danh sách yêu thích!'
                  : 'Đã bỏ khỏi danh sách yêu thích!',
            ),
            backgroundColor: AppColors.primary,
          ),
        );
      }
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
      if (mounted) setState(() => _isTogglingSave = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final images = product.images;
    final seller = product.seller;
    final isWide = Responsive.isWide(context);
    final isSaved = ref.watch(savedProductIdsProvider).contains(product.id);
    final cartCount = ref.watch(cartCountProvider);
    final userPos = ref.watch(userLocationProvider);
    final distanceText =
        (userPos != null &&
            product.latitude != null &&
            product.longitude != null)
        ? LocationService.formatDistance(
            LocationService.calculateDistance(
              lat1: userPos.latitude,
              lon1: userPos.longitude,
              lat2: product.latitude,
              lon2: product.longitude,
            ),
          )
        : '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết sản phẩm'),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.flag_outlined,
              size: 20,
              color: AppColors.error,
            ),
            tooltip: 'Báo cáo vi phạm',
            onPressed: () => _showReportDialog(context),
          ),
          IconButton(
            icon: const Icon(Icons.share_outlined, size: 20),
            tooltip: 'Chia sẻ sản phẩm',
            onPressed: () => _handleShare(product),
          ),
          IconButton(
            icon: Icon(
              isSaved ? Icons.favorite : Icons.favorite_border,
              size: 21,
              color: isSaved ? AppColors.primaryOf(context) : null,
            ),
            tooltip: isSaved ? 'Bỏ yêu thích' : 'Yêu thích',
            onPressed: _isTogglingSave
                ? null
                : () => _handleToggleSave(product),
          ),
          IconButton(
            icon: Badge(
              isLabelVisible: cartCount > 0,
              label: Text('$cartCount'),
              backgroundColor: AppColors.primaryOf(context),
              child: const Icon(Icons.shopping_cart_outlined, size: 21),
            ),
            tooltip: 'Giỏ hàng',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CartScreen()),
              );
            },
          ),
        ],
      ),
      body: isWide
          ? ResponsiveCenterBox(
              maxWidth: 1100,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: SingleChildScrollView(
                child: _buildWideLayout(
                  context,
                  product,
                  images,
                  seller,
                  distanceText,
                ),
              ),
            )
          : SingleChildScrollView(
              child: _buildMobileLayout(
                context,
                product,
                images,
                seller,
                distanceText,
              ),
            ),
      bottomSheet: isWide ? null : _buildMobileBottomSheet(),
    );
  }

  Widget _buildWideLayout(
    BuildContext context,
    ProductModel product,
    List<String> images,
    UserProfile? seller,
    String distanceText,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Cột trái: Thư viện ảnh
        Expanded(
          flex: 5,
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderOf(context)),
                  color: AppColors.surfaceOf(context),
                ),
                clipBehavior: Clip.antiAlias,
                child: AspectRatio(
                  aspectRatio: 1.15,
                  child: images.isNotEmpty
                      ? AppProductImage(
                          imageUrl:
                              images[_currentImageIndex.clamp(
                                0,
                                images.length - 1,
                              )],
                          fit: BoxFit.cover,
                          iconSize: 48,
                        )
                      : const Center(
                          child: Icon(
                            Icons.photo_camera_outlined,
                            size: 54,
                            color: AppColors.textMuted,
                          ),
                        ),
                ),
              ),
              if (images.length > 1) ...[
                const SizedBox(height: 12),
                SizedBox(
                  height: 72,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: images.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 8),
                    itemBuilder: (context, idx) {
                      final isSelected = idx == _currentImageIndex;
                      return GestureDetector(
                        onTap: () => setState(() => _currentImageIndex = idx),
                        child: Container(
                          width: 72,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primaryOf(context)
                                  : AppColors.borderOf(context),
                              width: isSelected ? 2.5 : 1,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: AppProductImage(
                            imageUrl: images[idx],
                            fit: BoxFit.cover,
                            iconSize: 22,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 32),

        // Cột phải: Thông tin, giá, người bán & CTA
        Expanded(
          flex: 6,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (product.isSos) _buildSosAlertBanner(),

              // Loại bài viết & Trạng thái
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildPostTypeBadge(product),
                  _buildStatusBadge(product),
                ],
              ),
              const SizedBox(height: 10),

              // Giá bán
              Text(
                product.isFree
                    ? (product.isSos
                          ? 'Cần giúp đỡ khẩn cấp (0đ)'
                          : 'Tặng miễn phí 0đ')
                    : Formatters.formatCurrency(product.price),
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: product.isSos
                      ? const Color(0xFFDC2626)
                      : (product.isFree
                            ? AppColors.success
                            : AppColors.primary),
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 12),

              // Tiêu đề
              Text(
                product.title,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimaryOf(context),
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 10),

              // Vị trí & thời gian
              InkWell(
                onTap: () {
                  LocationService.openGoogleMaps(
                    latitude: product.latitude,
                    longitude: product.longitude,
                    locationName: product.locationName,
                  );
                },
                child: Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 16,
                      color: AppColors.primaryOf(context),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        distanceText.isNotEmpty
                            ? '${product.locationName ?? "ĐH Huế"} (Cách $distanceText - Xem Maps)'
                            : '${product.locationName ?? "Khuôn viên trường"} (Xem Maps)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.primaryDarkOf(context),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      Formatters.formatDateTime(product.createdAt),
                      style: TextStyle(
                        color: AppColors.textMutedOf(context),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Cụm nút Chat, Thêm vào giỏ, Mua & Lưu trên Web/iPad
              Row(
                children: [
                  SizedBox(
                    width: 48,
                    height: 48,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        side: BorderSide(color: AppColors.borderOf(context)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: _isStartingChat ? null : _handleStartChat,
                      child: _isStartingChat
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(
                              Icons.chat_bubble_outline,
                              size: 20,
                              color: AppColors.textPrimaryOf(context),
                            ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 5,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                        foregroundColor: AppColors.primaryOf(context),
                        side: BorderSide(
                          color: AppColors.primaryOf(context),
                          width: 1.2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: product.status == 'sold'
                          ? null
                          : _handleAddToCart,
                      icon: const Icon(Icons.add_shopping_cart_outlined, size: 18),
                      label: const Text(
                        'Thêm vào giỏ',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 6,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed:
                          product.status == 'sold' ? null : _handleBuyNow,
                      icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                      label: Text(
                        product.status == 'sold' ? 'Đã bán' : 'Mua hàng ngay',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Builder(
                    builder: (context) {
                      final isSaved = ref
                          .watch(savedProductIdsProvider)
                          .contains(product.id);
                      return SizedBox(
                        width: 48,
                        height: 48,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.zero,
                            side: BorderSide(
                              color: isSaved
                                  ? AppColors.primaryOf(context)
                                  : AppColors.borderOf(context),
                            ),
                            backgroundColor: isSaved
                                ? AppColors.primaryTintOf(context)
                                : null,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: _isTogglingSave
                              ? null
                              : () => _handleToggleSave(product),
                          child: Icon(
                            isSaved ? Icons.favorite : Icons.favorite_border,
                            size: 21,
                            color: isSaved
                                ? AppColors.primaryOf(context)
                                : AppColors.textSecondaryOf(context),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Divider(),
              const SizedBox(height: 16),

              // Người đăng
              _buildSellerCard(seller),
              const SizedBox(height: 16),
              _buildReviewsSection(seller),
              const SizedBox(height: 20),
              const Divider(),
              const SizedBox(height: 16),

              // Mô tả
              _buildDescriptionSection(product),
              const SizedBox(height: 16),

              // Mẹo an toàn
              _buildSafetyTip(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMobileLayout(
    BuildContext context,
    ProductModel product,
    List<String> images,
    UserProfile? seller,
    String distanceText,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Image Gallery
        if (images.isNotEmpty)
          Stack(
            alignment: Alignment.bottomCenter,
            children: [
              SizedBox(
                height: 320,
                child: PageView.builder(
                  itemCount: images.length,
                  onPageChanged: (idx) {
                    setState(() => _currentImageIndex = idx);
                  },
                  itemBuilder: (context, idx) {
                    final img = AppProductImage(
                      imageUrl: images[idx],
                      fit: BoxFit.cover,
                      width: double.infinity,
                      iconSize: 48,
                    );
                    return idx == 0
                        ? Hero(tag: 'product-image-${product.id}', child: img)
                        : img;
                  },
                ),
              ),
              if (images.length > 1)
                Positioned(
                  bottom: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      '${_currentImageIndex + 1}/${images.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          )
        else
          Container(
            height: 220,
            color: AppColors.surfaceOverlayOf(context),
            child: Center(
              child: Icon(
                Icons.image_not_supported,
                size: 54,
                color: AppColors.textMutedOf(context),
              ),
            ),
          ),

        // Khối 1: giá + tiêu đề + địa điểm
        _detailSection(
          context,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (product.isSos) _buildSosAlertBanner(),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildPostTypeBadge(product),
                  _buildStatusBadge(product),
                ],
              ),
              const SizedBox(height: 12),

              Text(
                product.isFree
                    ? (product.isSos
                          ? 'Cần giúp đỡ khẩn cấp (0đ)'
                          : 'Tặng miễn phí 0đ')
                    : Formatters.formatCurrency(product.price),
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: product.isSos
                      ? const Color(0xFFDC2626)
                      : (product.isFree
                            ? AppColors.success
                            : AppColors.priceOf(context)),
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 8),

              Text(
                product.title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimaryOf(context),
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 12),

              InkWell(
                onTap: () {
                  LocationService.openGoogleMaps(
                    latitude: product.latitude,
                    longitude: product.longitude,
                    locationName: product.locationName,
                  );
                },
                child: Row(
                  children: [
                    Icon(
                      Icons.location_on,
                      size: 16,
                      color: AppColors.primaryOf(context),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        distanceText.isNotEmpty
                            ? '${product.locationName ?? "ĐH Huế"} (Cách $distanceText - Xem Maps)'
                            : '${product.locationName ?? "Khuôn viên trường"} (Xem Maps)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.primaryDarkOf(context),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      Formatters.formatDateTime(product.createdAt),
                      style: TextStyle(
                        color: AppColors.textMutedOf(context),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Khối 2: người đăng + đánh giá
        _detailSection(
          context,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSellerCard(seller),
              const SizedBox(height: 16),
              _buildReviewsSection(seller),
            ],
          ),
        ),

        // Khối 3: mô tả + mẹo an toàn
        _detailSection(
          context,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDescriptionSection(product),
              const SizedBox(height: 16),
              _buildSafetyTip(),
            ],
          ),
        ),
        const SizedBox(height: 90),
      ],
    );
  }

  /// Khối trắng full-width, cách nhau bằng dải nền xám (giống trang chi tiết Oreka).
  Widget _detailSection(BuildContext context, {required Widget child}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(16),
      color: AppColors.surfaceOf(context),
      child: child,
    );
  }

  Widget _buildStatusBadge(ProductModel product) {
    Color bg;
    Color border;
    Color color;
    String label;

    switch (product.status) {
      case 'reserved':
        bg = AppColors.warningBgOf(context);
        border = AppColors.warningOf(context).withValues(alpha: 0.4);
        color = AppColors.warningOf(context);
        label = 'Đang giữ chỗ';
        break;
      case 'sold':
        bg = AppColors.surfaceOverlayOf(context);
        border = AppColors.borderOf(context);
        color = AppColors.textSecondaryOf(context);
        label = 'Đã bán';
        break;
      case 'hidden':
        bg = AppColors.surfaceOverlayOf(context);
        border = AppColors.borderSubtleOf(context);
        color = AppColors.textMutedOf(context);
        label = 'Tạm ẩn';
        break;
      case 'available':
      default:
        bg = AppColors.successBgOf(context);
        border = AppColors.successOf(context).withValues(alpha: 0.4);
        color = AppColors.successOf(context);
        label = 'Đang bán';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: border, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPostTypeBadge(ProductModel product) {
    final isDark = AppColors.isDark(context);
    Color bg;
    Color border;
    Color color;
    IconData icon;
    String label;

    switch (product.postType) {
      case 'sos':
        bg = isDark ? const Color(0xFF450A0A) : const Color(0xFFFEE2E2);
        border = isDark ? const Color(0xFF991B1B) : const Color(0xFFFCA5A5);
        color = isDark ? const Color(0xFFF87171) : const Color(0xFFDC2626);
        icon = Icons.emergency_rounded;
        label = 'SOS CẦU CỨU';
        break;
      case 'buy':
        bg = isDark ? const Color(0xFF451A03) : const Color(0xFFFEF3C7);
        border = isDark ? const Color(0xFF92400E) : const Color(0xFFFDE68A);
        color = isDark ? const Color(0xFFFBBF24) : const Color(0xFFD97706);
        icon = Icons.search_rounded;
        label = 'CẦN MUA GẤP';
        break;
      case 'giveaway':
        bg = isDark ? const Color(0xFF064E3B) : const Color(0xFFD1FAE5);
        border = isDark ? const Color(0xFF065F46) : const Color(0xFFA7F3D0);
        color = isDark ? const Color(0xFF34D399) : const Color(0xFF059669);
        icon = Icons.volunteer_activism_rounded;
        label = 'TẶNG 0đ';
        break;
      case 'lost_found':
        bg = isDark ? const Color(0xFF042F2E) : const Color(0xFFCCFBF1);
        border = isDark ? const Color(0xFF115E59) : const Color(0xFF99F6E4);
        color = isDark ? const Color(0xFF5EEAD4) : const Color(0xFF0F766E);
        icon = Icons.campaign_rounded;
        label = 'TÌM ĐỒ RƠI';
        break;
      case 'sell':
      default:
        bg = AppColors.primaryTintOf(context);
        border = AppColors.primaryLightOf(context);
        color = AppColors.primaryOf(context);
        icon = Icons.sell_outlined;
        label = 'CẦN BÁN';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: border, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSosAlertBanner() {
    final isDark = AppColors.isDark(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF450A0A) : const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isDark ? const Color(0xFF991B1B) : const Color(0xFFFCA5A5),
          width: 1.2,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.emergency_rounded,
            color: isDark ? const Color(0xFFF87171) : const Color(0xFFDC2626),
            size: 24,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TIN CẦU CỨU / HỖ TRỢ KHẨN CẤP (CAMPUS SOS)',
                  style: TextStyle(
                    color: isDark
                        ? const Color(0xFFFCA5A5)
                        : const Color(0xFFB91C1C),
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Bạn sinh viên đang cần hỗ trợ gấp trong khuôn viên trường. Hãy nhắn tin hoặc gọi điện trực tiếp để giúp đỡ bạn ấy ngay nhé!',
                  style: TextStyle(
                    color: isDark
                        ? const Color(0xFFFECACA)
                        : const Color(0xFF7F1D1D),
                    fontSize: 11,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSellerCard(UserProfile? seller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Thông tin người đăng',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surfaceOf(context),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderOf(context), width: 1),
          ),
          child: Row(
            children: [
              Stack(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: AppColors.primaryTintOf(context),
                    child: Icon(
                      Icons.person,
                      color: AppColors.primaryOf(context),
                      size: 24,
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 11,
                      height: 11,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: seller?.isOnline == true
                            ? const Color(0xFF10B981)
                            : const Color(0xFF9CA3AF),
                        border: Border.all(
                          color: Theme.of(context).cardColor,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            seller?.fullName ?? 'Sinh viên trường',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                              color: AppColors.textPrimaryOf(context),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (seller?.isStudentVerified == true) ...[
                          const SizedBox(width: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 1.5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primaryTintOf(context),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: AppColors.primaryLightOf(context),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.verified,
                                  size: 11,
                                  color: AppColors.primaryOf(context),
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  'Đã xác thực',
                                  style: TextStyle(
                                    color: AppColors.primaryDarkOf(context),
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      seller?.university ?? 'Đại học Huế',
                      style: TextStyle(
                        color: AppColors.textSecondaryOf(context),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: seller?.isOnline == true
                                ? const Color(0xFF10B981)
                                : const Color(0xFF9CA3AF),
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          seller?.onlineStatusText ?? 'Chưa có thông tin',
                          style: TextStyle(
                            fontSize: 11,
                            color: seller?.isOnline == true
                                ? const Color(0xFF059669)
                                : AppColors.textSecondaryOf(context),
                            fontWeight: seller?.isOnline == true
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                    if (seller?.studentId != null) ...[
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryTintOf(context),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: AppColors.primaryLightOf(context),
                          ),
                        ),
                        child: Text(
                          'MSSV: ${seller!.studentId}',
                          style: TextStyle(
                            color: AppColors.primaryDarkOf(context),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.warningBg,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.star, color: AppColors.warning, size: 14),
                    const SizedBox(width: 3),
                    Text(
                      (seller?.ratingAvg ?? 5.0).toStringAsFixed(1),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        color: AppColors.warning,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _showReviewDialog(
    BuildContext context,
    UserProfile seller,
  ) async {
    int rating = 5;
    final commentController = TextEditingController();
    bool isSubmitting = false;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceOf(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Đánh giá uy tín người bán',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 20),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Người bán: ${seller.fullName} (${seller.university})',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(5, (index) {
                        final starIndex = index + 1;
                        return IconButton(
                          icon: Icon(
                            starIndex <= rating
                                ? Icons.star
                                : Icons.star_border,
                            color: const Color(0xFFF59E0B),
                            size: 32,
                          ),
                          onPressed: () {
                            setModalState(() => rating = starIndex);
                          },
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: commentController,
                    maxLines: 3,
                    maxLength: 200,
                    decoration: InputDecoration(
                      hintText: 'Nhận xét về thái độ, đúng hẹn, chất lượng đồ dùng...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: FilledButton(
                      onPressed: isSubmitting
                          ? null
                          : () async {
                              setModalState(() => isSubmitting = true);
                              try {
                                await ref
                                    .read(productControllerProvider)
                                    .submitReview(
                                      sellerId: seller.id,
                                      productId: widget.product.id,
                                      rating: rating,
                                      comment: commentController.text,
                                    );
                                ref.invalidate(
                                  sellerReviewsProvider(seller.id),
                                );
                                ref.invalidate(productsProvider);
                                if (context.mounted) {
                                  Navigator.pop(ctx);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Đã gửi đánh giá uy tín thành công! Cảm ơn bạn.',
                                      ),
                                      backgroundColor: AppColors.success,
                                    ),
                                  );
                                }
                              } catch (e) {
                                setModalState(() => isSubmitting = false);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(ErrorFormatter.format(e)),
                                      backgroundColor: AppColors.error,
                                    ),
                                  );
                                }
                              }
                            },
                      child: isSubmitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              'Gửi đánh giá',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildReviewsSection(UserProfile? seller) {
    if (seller == null) return const SizedBox.shrink();

    final reviewsAsync = ref.watch(sellerReviewsProvider(seller.id));
    final currentUser = ref.watch(supabaseClientProvider).auth.currentUser;
    final isMe = currentUser?.id == seller.id;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.rate_review_outlined,
                  size: 17,
                  color: AppColors.primary,
                ),
                SizedBox(width: 6),
                Text(
                  'Đánh giá & Uy tín',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            if (!isMe && currentUser != null)
              TextButton.icon(
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: const Icon(Icons.rate_review, size: 14),
                label: const Text(
                  'Viết đánh giá',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
                onPressed: () => _showReviewDialog(context, seller),
              ),
          ],
        ),
        const SizedBox(height: 10),
        reviewsAsync.when(
          data: (reviews) {
            if (reviews.isEmpty) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceOf(context),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.borderOf(context)),
                ),
                child: const Text(
                  'Chưa có nhận xét nào. Hãy đánh giá sau khi giao dịch để giúp các bạn sinh viên khác an tâm hơn!',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
              );
            }

            return Column(
              children: reviews.take(3).map((rev) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceOf(context),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.borderOf(context)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 10,
                                backgroundColor: AppColors.primaryTintOf(
                                  context,
                                ),
                                child: Icon(
                                  Icons.person,
                                  size: 12,
                                  color: AppColors.primaryOf(context),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                rev.reviewer?.fullName ?? 'Sinh viên',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: List.generate(
                              5,
                              (i) => Icon(
                                i < rev.rating ? Icons.star : Icons.star_border,
                                size: 13,
                                color: const Color(0xFFF59E0B),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (rev.comment.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          rev.comment,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textSecondaryOf(context),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              }).toList(),
            );
          },
          loading: () => const SizedBox(
            height: 30,
            child: Center(
              child: SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          ),
          error: (_, _) => const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _buildDescriptionSection(ProductModel product) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Mô tả sản phẩm',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text(
          product.description != null && product.description!.isNotEmpty
              ? product.description!
              : 'Người bán chưa để lại mô tả chi tiết.',
          style: TextStyle(
            fontSize: 14,
            height: 1.5,
            color: AppColors.textSecondaryOf(context),
          ),
        ),
      ],
    );
  }

  Widget _buildSafetyTip() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.primaryTintOf(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primaryLightOf(context), width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.shield_outlined,
            size: 18,
            color: AppColors.primaryOf(context),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Mẹo an toàn: Hãy hẹn gặp người bán tại các địa điểm công cộng trong trường (thư viện, căng-tin, sảnh giảng đường, KTX Đống Đa/Trường Bia) để kiểm tra hàng trước khi thanh toán.',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.primaryDarkOf(context),
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileBottomSheet() {
    final product = widget.product;
    final isSaved = ref.watch(savedProductIdsProvider).contains(product.id);
    final isSold = product.status == 'sold';
    final priceText = product.isFree
        ? 'Tặng 0đ'
        : Formatters.formatCurrency(product.price);

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        border: Border(top: BorderSide(color: AppColors.borderOf(context))),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Giá',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textMutedOf(context),
                    ),
                  ),
                  Text(
                    priceText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.priceOf(context),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              tooltip: 'Nhắn tin',
              onPressed: _isStartingChat ? null : _handleStartChat,
              style: IconButton.styleFrom(
                fixedSize: const Size(44, 44),
                side: BorderSide(color: AppColors.borderOf(context)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: _isStartingChat
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(
                      Icons.chat_bubble_outline,
                      size: 20,
                      color: AppColors.textPrimaryOf(context),
                    ),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 44),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                foregroundColor: isSaved
                    ? AppColors.primaryOf(context)
                    : AppColors.textPrimaryOf(context),
                backgroundColor: isSaved
                    ? AppColors.primaryTintOf(context)
                    : null,
                side: BorderSide(
                  color: isSaved
                      ? AppColors.primaryOf(context)
                      : AppColors.borderOf(context),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _isTogglingSave
                  ? null
                  : () => _handleToggleSave(product),
              icon: Icon(
                isSaved ? Icons.favorite : Icons.favorite_border,
                size: 18,
              ),
              label: const Text(
                'Lưu',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size(86, 44),
                padding: const EdgeInsets.symmetric(horizontal: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: isSold ? null : _handleBuyNow,
              child: Text(
                isSold ? 'Đã bán' : 'Mua',
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showReportDialog(BuildContext context) {
    String selectedReason =
        'Bán đề thi bí mật, tài liệu gian lận, thi hộ/học hộ';
    final detailsController = TextEditingController();

    final reasons = [
      'Bán đề thi bí mật, tài liệu gian lận, thi hộ/học hộ',
      'Hàng giả, lừa đảo, không đúng mô tả',
      'Hàng cấm, vũ khí, chất kích thích, cồn trong KTX',
      'Nội dung quấy rối, xúc phạm, thông tin sai sự thật',
      'Lý do khác',
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceOf(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.errorBgOf(context),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.flag_outlined,
                      color: AppColors.errorOf(context),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Báo cáo tin đăng vi phạm',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimaryOf(context),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Ban quản trị ĐH Huế sẽ kiểm tra và gỡ bài viết hoặc khóa tài khoản nếu có hành vi vi phạm.',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondaryOf(context),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Lý do báo cáo *',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              const SizedBox(height: 8),
              ...reasons.map((r) {
                final isSelected = selectedReason == r;
                return InkWell(
                  onTap: () {
                    setSheetState(() => selectedReason = r);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Icon(
                          isSelected
                              ? Icons.radio_button_checked
                              : Icons.radio_button_off,
                          size: 18,
                          color: isSelected
                              ? AppColors.primaryOf(context)
                              : AppColors.textMutedOf(context),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            r,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                              color: isSelected
                                  ? AppColors.textPrimaryOf(context)
                                  : AppColors.textSecondaryOf(context),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 12),
              TextField(
                controller: detailsController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Mô tả thêm (không bắt buộc)',
                  hintText:
                      'Cung cấp thêm thông tin giúp Admin xử lý nhanh hơn...',
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () async {
                  Navigator.pop(ctx);
                  try {
                    await ref
                        .read(productControllerProvider)
                        .reportProduct(
                          productId: widget.product.id,
                          reason: selectedReason,
                          details: detailsController.text.trim().isNotEmpty
                              ? detailsController.text.trim()
                              : null,
                        );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Đã gửi báo cáo vi phạm đến Quản trị viên ĐH Huế!',
                          ),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(ErrorFormatter.format(e)),
                          backgroundColor: AppColors.error,
                        ),
                      );
                    }
                  }
                },
                child: const Text('Gửi báo cáo vi phạm'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
