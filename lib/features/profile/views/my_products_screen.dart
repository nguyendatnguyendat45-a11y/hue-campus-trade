import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/product_image.dart';
import '../../../core/utils/error_formatter.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../product/controllers/product_controller.dart';
import '../../product/models/product.dart';
import '../../product/views/product_detail_screen.dart';

class MyProductsScreen extends ConsumerWidget {
  const MyProductsScreen({super.key});

  Future<void> _handleChangeStatus(
    BuildContext context,
    WidgetRef ref,
    ProductModel product,
    String newStatus,
  ) async {
    const statusLabels = {
      'available': 'Còn hàng',
      'reserved': 'Đang giữ chỗ',
      'sold': 'Đã bán',
      'hidden': 'Tạm ẩn tin',
    };
    final label = statusLabels[newStatus] ?? newStatus;

    try {
      await ref.read(productControllerProvider).updateProductStatus(
            productId: product.id,
            newStatus: newStatus,
          );

      ref.invalidate(myProductsProvider);
      ref.invalidate(productsProvider);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Đã cập nhật trạng thái: "$label"'),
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
  }

  Future<void> _handleDelete(
    BuildContext context,
    WidgetRef ref,
    ProductModel product,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceOf(context),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: AppColors.borderSubtleOf(context), width: 1),
        ),
        title: Row(
          children: [
            Icon(Icons.delete_outline, color: AppColors.errorOf(context), size: 20),
            const SizedBox(width: 8),
            Text('Xác nhận xóa bài đăng',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: AppColors.textPrimaryOf(context),
                )),
          ],
        ),
        content: Text(
          'Bạn có chắc muốn xóa tin "${product.title}" không? Hành động này không thể hoàn tác.',
          style: TextStyle(color: AppColors.textSecondaryOf(context), fontSize: 14),
        ),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 42),
                    side: BorderSide(color: AppColors.borderOf(context)),
                    foregroundColor: AppColors.textSecondaryOf(context),
                  ),
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Hủy'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.errorBgOf(context),
                    foregroundColor: AppColors.errorOf(context),
                    minimumSize: const Size(0, 42),
                  ),
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Xóa tin'),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await ref.read(productControllerProvider).deleteProduct(product.id);
      ref.invalidate(myProductsProvider);
      ref.invalidate(productsProvider);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đã xóa bài đăng thành công!'),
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
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final myProductsAsync = ref.watch(myProductsProvider);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Quản lý tin đăng'),
          bottom: TabBar(
            indicatorColor: AppColors.primaryOf(context),
            indicatorWeight: 2.5,
            labelColor: AppColors.primaryOf(context),
            unselectedLabelColor: AppColors.textSecondaryOf(context),
            labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
            tabs: const [
              Tab(text: 'Đang bán'),
              Tab(text: 'Đã bán'),
              Tab(text: 'Tạm ẩn'),
            ],
          ),
        ),
        body: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(myProductsProvider);
          },
          child: myProductsAsync.when(
            data: (products) {
              final activeProducts = products
                  .where((p) => p.status == 'available' || p.status == 'reserved')
                  .toList();
              final soldProducts =
                  products.where((p) => p.status == 'sold').toList();
              final hiddenProducts =
                  products.where((p) => p.status == 'hidden').toList();

              return ResponsiveCenterBox(
                maxWidth: 1000,
                child: TabBarView(
                  children: [
                    _ProductListTab(
                      products: activeProducts,
                      emptyMessage: 'Bạn chưa có bài đăng nào đang bán',
                      emptySubMessage: 'Bấm Đăng tin mới để đăng bán máy ảnh, ống kính hoặc phụ kiện!',
                      onChangeStatus: (p, status) =>
                          _handleChangeStatus(context, ref, p, status),
                      onDelete: (p) => _handleDelete(context, ref, p),
                    ),
                    _ProductListTab(
                      products: soldProducts,
                      emptyMessage: 'Chưa có món đồ nào đã bán',
                      emptySubMessage:
                          'Khi hoàn tất trao đổi thành công, bạn có thể chuyển trạng thái sang Đã bán tại đây',
                      onChangeStatus: (p, status) =>
                          _handleChangeStatus(context, ref, p, status),
                      onDelete: (p) => _handleDelete(context, ref, p),
                    ),
                    _ProductListTab(
                      products: hiddenProducts,
                      emptyMessage: 'Không có tin đăng nào bị ẩn',
                      emptySubMessage:
                          'Bạn có thể tạm ẩn tin khi tạm ngưng giao dịch hoặc đang kiểm tra thiết bị',
                      onChangeStatus: (p, status) =>
                          _handleChangeStatus(context, ref, p, status),
                      onDelete: (p) => _handleDelete(context, ref, p),
                    ),
                  ],
                ),
              );
            },
            loading: () => const Center(
              child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2),
            ),
            error: (err, stack) => SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.65,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline,
                            size: 36, color: AppColors.error),
                        const SizedBox(height: 12),
                        Text(
                          ErrorFormatter.format(err),
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          onPressed: () => ref.invalidate(myProductsProvider),
                          icon: const Icon(Icons.refresh, size: 16),
                          label: const Text('Thử lại'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProductListTab extends StatelessWidget {
  final List<ProductModel> products;
  final String emptyMessage;
  final String emptySubMessage;
  final Function(ProductModel, String) onChangeStatus;
  final Function(ProductModel) onDelete;

  const _ProductListTab({
    required this.products,
    required this.emptyMessage,
    required this.emptySubMessage,
    required this.onChangeStatus,
    required this.onDelete,
  });

  Widget _buildStatusChip(BuildContext context, String status) {
    Color bg;
    Color border;
    Color text;
    String label;
    IconData icon;

    switch (status) {
      case 'reserved':
        bg = AppColors.warningBgOf(context);
        border = AppColors.warningOf(context).withValues(alpha: 0.3);
        text = AppColors.warningOf(context);
        label = 'Đang giữ chỗ';
        icon = Icons.pause_circle_outline;
        break;
      case 'sold':
        bg = AppColors.surfaceOverlayOf(context);
        border = AppColors.borderSubtleOf(context);
        text = AppColors.textSecondaryOf(context);
        label = 'Đã bán';
        icon = Icons.check_circle_outline;
        break;
      case 'hidden':
        bg = AppColors.surfaceOverlayOf(context);
        border = AppColors.borderSubtleOf(context);
        text = AppColors.textMutedOf(context);
        label = 'Tạm ẩn';
        icon = Icons.visibility_off_outlined;
        break;
      case 'available':
      default:
        bg = AppColors.successBgOf(context);
        border = AppColors.successOf(context).withValues(alpha: 0.3);
        text = AppColors.successOf(context);
        label = 'Còn hàng';
        icon = Icons.storefront;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: border, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: text),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(color: text, fontSize: 11, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.6,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceOverlayOf(context),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.inventory_2_outlined,
                        size: 40, color: AppColors.textMutedOf(context)),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    emptyMessage,
                    style: TextStyle(
                      fontSize: 15,
                      color: AppColors.textPrimaryOf(context),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    emptySubMessage,
                    style: TextStyle(fontSize: 13, color: AppColors.textSecondaryOf(context)),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(12),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: AppColors.surfaceOf(context),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderSubtleOf(context), width: 1),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProductDetailScreen(product: product),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: product.images.isNotEmpty
                              ? AppProductImage(
                                  imageUrl: product.images.first,
                                  width: 76,
                                  height: 76,
                                  fit: BoxFit.cover,
                                  iconSize: 28,
                                )
                              : Container(
                                  width: 76,
                                  height: 76,
                                  color: AppColors.surfaceOverlayOf(context),
                                  child: Icon(Icons.image,
                                      size: 32, color: AppColors.textMutedOf(context)),
                                ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      product.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                        color: AppColors.textPrimaryOf(context),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  _buildStatusChip(context, product.status),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                product.isFree
                                    ? 'Tặng 0đ'
                                    : Formatters.formatCurrency(product.price),
                                style: TextStyle(
                                  color: product.isFree
                                      ? AppColors.successOf(context)
                                      : AppColors.primaryOf(context),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Đăng lúc: ${Formatters.formatDateTime(product.createdAt)}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textMutedOf(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Divider(height: 18, color: AppColors.borderSubtleOf(context)),

                    // Actions Bar: 1-Tap Status Switcher & Delete
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Quick 1-tap Popup Menu
                        PopupMenuButton<String>(
                          tooltip: 'Chuyển trạng thái 1-chạm',
                          onSelected: (newStatus) => onChangeStatus(product, newStatus),
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              value: 'available',
                              child: Row(
                                children: [
                                  Icon(Icons.check_circle, color: AppColors.successOf(context), size: 18),
                                  const SizedBox(width: 8),
                                  const Text('Còn hàng (Đang mở bán)'),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: 'reserved',
                              child: Row(
                                children: [
                                  Icon(Icons.pause_circle_outline, color: AppColors.warningOf(context), size: 18),
                                  const SizedBox(width: 8),
                                  const Text('Đang giữ chỗ cho bạn học'),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: 'sold',
                              child: Row(
                                children: [
                                  Icon(Icons.done_all, color: AppColors.primaryOf(context), size: 18),
                                  const SizedBox(width: 8),
                                  const Text('Đã bán thành công'),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: 'hidden',
                              child: Row(
                                children: [
                                  Icon(Icons.visibility_off_outlined, color: AppColors.textMutedOf(context), size: 18),
                                  const SizedBox(width: 8),
                                  const Text('Tạm ẩn tin khỏi Chợ'),
                                ],
                              ),
                            ),
                          ],
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.primaryTintOf(context),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColors.primaryTintOf(context)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.swap_horiz, size: 16, color: AppColors.primaryOf(context)),
                                const SizedBox(width: 4),
                                Text(
                                  'Đổi trạng thái',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primaryDarkOf(context),
                                  ),
                                ),
                                Icon(Icons.arrow_drop_down, size: 16, color: AppColors.primaryOf(context)),
                              ],
                            ),
                          ),
                        ),

                        // Delete Button
                        OutlinedButton.icon(
                          icon: Icon(
                            Icons.delete_outline,
                            size: 15,
                            color: AppColors.errorOf(context),
                          ),
                          label: Text(
                            'Xóa tin',
                            style: TextStyle(color: AppColors.errorOf(context), fontSize: 12.5),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: AppColors.errorOf(context).withValues(alpha: 0.2), width: 1),
                            backgroundColor: AppColors.errorBgOf(context),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            minimumSize: const Size(60, 32),
                          ),
                          onPressed: () => onDelete(product),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
