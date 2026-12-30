import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/error_formatter.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../core/widgets/product_image.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../product/models/product.dart';
import '../../product/views/product_detail_screen.dart';
import '../controllers/cart_controller.dart';

/// Mở bottom sheet xác nhận đặt mua (dùng chung cho Giỏ hàng & Chi tiết sản phẩm).
Future<bool> showOrderCheckoutSheet({
  required BuildContext context,
  required WidgetRef ref,
  required List<CartProductItem> items,
}) async {
  final profile = ref.read(currentProfileProvider).value;
  final nameController = TextEditingController(text: profile?.fullName ?? '');
  final phoneController = TextEditingController(text: profile?.phone ?? '');
  final addressController = TextEditingController(
    text: items.isNotEmpty ? (items.first.product.locationName ?? '') : '',
  );
  final noteController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  String deliveryMethod = 'meetup'; // 'meetup' | 'delivery'
  final totalAmount = items.fold<double>(0, (sum, item) => sum + item.subtotal);
  final totalQty = items.fold<int>(0, (sum, item) => sum + item.entry.quantity);

  final confirmed = await showModalBottomSheet<bool>(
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
        child: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.shopping_bag_outlined,
                      color: AppColors.primaryOf(ctx),
                      size: 22,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Xác nhận mua hàng',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimaryOf(ctx),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 20),
                      onPressed: () => Navigator.pop(ctx, false),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Tóm tắt sản phẩm
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.searchFillOf(ctx),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      for (final item in items.take(3))
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: SizedBox(
                                  width: 44,
                                  height: 44,
                                  child: item.product.images.isNotEmpty
                                      ? AppProductImage(
                                          imageUrl: item.product.images.first,
                                          fit: BoxFit.cover,
                                          iconSize: 20,
                                        )
                                      : Icon(
                                          Icons.photo_camera_outlined,
                                          color: AppColors.textMutedOf(ctx),
                                          size: 20,
                                        ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.product.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimaryOf(ctx),
                                      ),
                                    ),
                                    Text(
                                      'x${item.entry.quantity} • ${item.product.isFree ? "Tặng 0đ" : Formatters.formatCurrency(item.product.price)}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondaryOf(ctx),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (items.length > 3)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Và ${items.length - 3} sản phẩm khác...',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondaryOf(ctx),
                            ),
                          ),
                        ),
                      const Divider(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Tổng cộng ($totalQty sản phẩm)',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondaryOf(ctx),
                            ),
                          ),
                          Text(
                            totalAmount == 0
                                ? '0đ'
                                : Formatters.formatCurrency(totalAmount),
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: AppColors.priceOf(ctx),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Hình thức nhận hàng
                Text(
                  'Hình thức nhận hàng',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimaryOf(ctx),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: const Center(
                          child: Text(
                            'Gặp mặt trực tiếp',
                            style: TextStyle(fontSize: 12.5),
                          ),
                        ),
                        selected: deliveryMethod == 'meetup',
                        onSelected: (_) =>
                            setSheetState(() => deliveryMethod = 'meetup'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ChoiceChip(
                        label: const Center(
                          child: Text(
                            'Giao tận nơi',
                            style: TextStyle(fontSize: 12.5),
                          ),
                        ),
                        selected: deliveryMethod == 'delivery',
                        onSelected: (_) =>
                            setSheetState(() => deliveryMethod = 'delivery'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Họ và tên người nhận *',
                    prefixIcon: Icon(Icons.person_outline, size: 20),
                  ),
                  validator: (val) => val == null || val.trim().isEmpty
                      ? 'Vui lòng nhập họ tên người nhận'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Số điện thoại liên hệ *',
                    hintText: '09xxxxxxxx',
                    prefixIcon: Icon(Icons.phone_outlined, size: 20),
                  ),
                  validator: (val) {
                    final cleaned = val?.trim() ?? '';
                    if (cleaned.isEmpty) {
                      return 'Vui lòng nhập số điện thoại';
                    }
                    if (cleaned.length < 9) {
                      return 'Số điện thoại chưa hợp lệ';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: addressController,
                  decoration: InputDecoration(
                    labelText: deliveryMethod == 'meetup'
                        ? 'Địa điểm hẹn gặp (ĐH Huế) *'
                        : 'Địa chỉ giao hàng *',
                    hintText: deliveryMethod == 'meetup'
                        ? 'VD: Sảnh thư viện ĐH Khoa học, KTX Đống Đa...'
                        : 'Số nhà, đường, phường/xã...',
                    prefixIcon: const Icon(Icons.location_on_outlined, size: 20),
                  ),
                  validator: (val) => val == null || val.trim().isEmpty
                      ? 'Vui lòng nhập địa điểm nhận hàng'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: noteController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Ghi chú (không bắt buộc)',
                    hintText: 'Thời gian nhận hàng, kiểm tra thiết bị...',
                    prefixIcon: Icon(Icons.edit_note_outlined, size: 20),
                  ),
                ),
                const SizedBox(height: 12),

                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primaryTintOf(ctx),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.primaryLightOf(ctx)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.payments_outlined,
                        size: 16,
                        color: AppColors.primaryOf(ctx),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Thanh toán khi nhận hàng (COD) sau khi kiểm tra sản phẩm trực tiếp.',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: AppColors.primaryDarkOf(ctx),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                FilledButton.icon(
                  onPressed: () {
                    if (!formKey.currentState!.validate()) return;
                    Navigator.pop(ctx, true);
                  },
                  icon: const Icon(Icons.check_circle_outline, size: 18),
                  label: Text(
                    totalAmount == 0
                        ? 'Xác nhận đặt nhận (0đ)'
                        : 'Xác nhận đặt hàng • ${Formatters.formatCurrency(totalAmount)}',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  nameController.dispose();
  phoneController.dispose();
  addressController.dispose();
  noteController.dispose();

  if (confirmed == true && context.mounted) {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.successBgOf(ctx),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check_circle_rounded,
                color: AppColors.successOf(ctx),
                size: 46,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Đặt mua thành công!',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimaryOf(ctx),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Đơn hàng gồm $totalQty sản phẩm đã được ghi nhận. Bạn sẽ thanh toán khi kiểm tra và nhận hàng trực tiếp.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondaryOf(ctx),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Hoàn tất'),
              ),
            ),
          ],
        ),
      ),
    );
    return true;
  }
  return false;
}

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartAsync = ref.watch(cartProductsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Giỏ hàng')),
      body: ResponsiveCenterBox(
        maxWidth: 960,
        child: RefreshIndicator(
          color: AppColors.primaryOf(context),
          onRefresh: () async {
            ref.invalidate(cartProductsProvider);
          },
          child: cartAsync.when(
            data: (items) {
              if (items.isEmpty) {
                return SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: SizedBox(
                    height: MediaQuery.of(context).size.height * 0.65,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceOverlayOf(context),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.shopping_cart_outlined,
                                size: 42,
                                color: AppColors.textMutedOf(context),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Giỏ hàng của bạn đang trống',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimaryOf(context),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Thêm máy ảnh, ống kính hoặc phụ kiện vào giỏ để đặt mua nhanh hơn!',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondaryOf(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }

              final selectedItems = items
                  .where(
                    (i) => i.entry.selected && i.product.status != 'sold',
                  )
                  .toList();
              final allSelected =
                  items.isNotEmpty && items.every((i) => i.entry.selected);
              final totalAmount = selectedItems.fold<double>(
                0,
                (sum, item) => sum + item.subtotal,
              );
              final totalQty = selectedItems.fold<int>(
                0,
                (sum, item) => sum + item.entry.quantity,
              );

              return Column(
                children: [
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) => _CartItemTile(
                        item: items[index],
                      ),
                    ),
                  ),
                  _buildBottomBar(
                    context,
                    ref,
                    allSelected: allSelected,
                    selectedItems: selectedItems,
                    totalAmount: totalAmount,
                    totalQty: totalQty,
                  ),
                ],
              );
            },
            loading: () => Center(
              child: CircularProgressIndicator(
                color: AppColors.primaryOf(context),
                strokeWidth: 2,
              ),
            ),
            error: (err, _) => SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.65,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 36,
                          color: AppColors.error,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          ErrorFormatter.format(err),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          onPressed: () => ref.invalidate(cartProductsProvider),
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

  Widget _buildBottomBar(
    BuildContext context,
    WidgetRef ref, {
    required bool allSelected,
    required List<CartProductItem> selectedItems,
    required double totalAmount,
    required int totalQty,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 16, 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        border: Border(top: BorderSide(color: AppColors.borderOf(context))),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Checkbox(
              value: allSelected,
              activeColor: AppColors.primaryOf(context),
              onChanged: (val) => ref
                  .read(cartItemsProvider.notifier)
                  .setAllSelected(val ?? false),
            ),
            const Text('Tất cả', style: TextStyle(fontSize: 12.5)),
            const Spacer(),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'Tổng cộng',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textMutedOf(context),
                  ),
                ),
                Text(
                  totalAmount == 0
                      ? '0đ'
                      : Formatters.formatCurrency(totalAmount),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.priceOf(context),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 12),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 44),
                padding: const EdgeInsets.symmetric(horizontal: 18),
              ),
              onPressed: selectedItems.isEmpty
                  ? null
                  : () async {
                      final ordered = await showOrderCheckoutSheet(
                        context: context,
                        ref: ref,
                        items: selectedItems,
                      );
                      if (ordered) {
                        await ref.read(cartItemsProvider.notifier).removeItems(
                              selectedItems.map((e) => e.product.id),
                            );
                      }
                    },
              child: Text('Mua hàng ($totalQty)'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CartItemTile extends ConsumerWidget {
  final CartProductItem item;

  const _CartItemTile({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ProductModel product = item.product;
    final entry = item.entry;
    final isSold = product.status == 'sold';
    final isDark = AppColors.isDark(context);

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderOf(context)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Checkbox(
            value: isSold ? false : entry.selected,
            activeColor: AppColors.primaryOf(context),
            onChanged: isSold
                ? null
                : (_) => ref
                    .read(cartItemsProvider.notifier)
                    .toggleSelected(product.id),
          ),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProductDetailScreen(product: product),
                ),
              );
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: 78,
                height: 78,
                color: isDark
                    ? const Color(0xFF1A1A20)
                    : const Color(0xFFF3F4F6),
                child: product.images.isNotEmpty
                    ? AppProductImage(
                        imageUrl: product.images.first,
                        fit: BoxFit.cover,
                        iconSize: 28,
                      )
                    : Icon(
                        Icons.photo_camera_outlined,
                        color: AppColors.textMutedOf(context),
                        size: 28,
                      ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  ProductDetailScreen(product: product),
                            ),
                          );
                        },
                        child: Text(
                          product.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: isSold
                                ? AppColors.textMutedOf(context)
                                : AppColors.textPrimaryOf(context),
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints(),
                      padding: const EdgeInsets.only(left: 6),
                      icon: Icon(
                        Icons.delete_outline,
                        size: 19,
                        color: AppColors.textMutedOf(context),
                      ),
                      tooltip: 'Xóa khỏi giỏ',
                      onPressed: () => ref
                          .read(cartItemsProvider.notifier)
                          .removeItem(product.id),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  isSold
                      ? 'Đã bán'
                      : (product.isFree
                          ? 'Tặng 0đ'
                          : Formatters.formatCurrency(product.price)),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: isSold
                        ? AppColors.textMutedOf(context)
                        : (product.isFree
                            ? AppColors.successOf(context)
                            : AppColors.priceOf(context)),
                  ),
                ),
                const SizedBox(height: 8),
                if (!isSold)
                  Row(
                    children: [
                      _qtyButton(
                        context,
                        icon: Icons.remove,
                        onTap: entry.quantity > 1
                            ? () => ref
                                .read(cartItemsProvider.notifier)
                                .setQuantity(product.id, entry.quantity - 1)
                            : null,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          '${entry.quantity}',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimaryOf(context),
                          ),
                        ),
                      ),
                      _qtyButton(
                        context,
                        icon: Icons.add,
                        onTap: () => ref
                            .read(cartItemsProvider.notifier)
                            .setQuantity(product.id, entry.quantity + 1),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _qtyButton(
    BuildContext context, {
    required IconData icon,
    required VoidCallback? onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: onTap,
      child: Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AppColors.borderOf(context)),
          color: onTap == null
              ? AppColors.searchFillOf(context)
              : AppColors.surfaceOf(context),
        ),
        child: Icon(
          icon,
          size: 15,
          color: onTap == null
              ? AppColors.textMutedOf(context)
              : AppColors.textPrimaryOf(context),
        ),
      ),
    );
  }
}
