import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/location_service.dart';
import '../controllers/product_controller.dart';

class ProductFilterSheet extends ConsumerStatefulWidget {
  const ProductFilterSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const ProductFilterSheet(),
    );
  }

  @override
  ConsumerState<ProductFilterSheet> createState() => _ProductFilterSheetState();
}

class _ProductFilterSheetState extends ConsumerState<ProductFilterSheet> {
  late int? _selectedCategoryId;
  late String? _selectedBrand;
  late PriceRangeFilter _selectedPriceRange;
  late ProductSortOrder _selectedSortOrder;

  @override
  void initState() {
    super.initState();
    final current = ref.read(productFilterProvider);
    _selectedCategoryId = ref.read(selectedCategoryProvider);
    _selectedBrand = current.brand;
    _selectedPriceRange = current.priceRange;
    _selectedSortOrder = current.sortOrder;
  }

  Widget _buildSectionTitle(BuildContext context, String title, {String? subtitle}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimaryOf(context),
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 11.5,
              color: AppColors.textMutedOf(context),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildChip({
    required BuildContext context,
    required String label,
    required bool isSelected,
    required ValueChanged<bool> onSelected,
    Widget? avatar,
    Color? selectedColor,
    Color? selectedTextColor,
    Color? selectedBorderColor,
  }) {
    final activeBg = selectedColor ?? AppColors.primaryTintOf(context);
    final activeText = selectedTextColor ?? AppColors.primaryOf(context);
    final activeBorder = selectedBorderColor ?? AppColors.primaryOf(context);

    return ChoiceChip(
      avatar: avatar,
      label: Text(label),
      selected: isSelected,
      showCheckmark: false,
      onSelected: onSelected,
      selectedColor: activeBg,
      backgroundColor: AppColors.surfaceOf(context),
      labelStyle: TextStyle(
        color: isSelected ? activeText : AppColors.textSecondaryOf(context),
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
        fontSize: 12.5,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: isSelected ? activeBorder : AppColors.borderSubtleOf(context),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final brandOptions = [...ProductFilter.popularBrands, 'Khác'];

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      decoration: BoxDecoration(
        color: AppColors.cardColorOf(context),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 10, bottom: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.borderSubtleOf(context),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.tune_rounded, color: AppColors.primaryOf(context), size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Bộ lọc nâng cao',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimaryOf(context),
                      ),
                    ),
                  ],
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _selectedCategoryId = null;
                      _selectedBrand = null;
                      _selectedPriceRange = PriceRangeFilter.all;
                      _selectedSortOrder = ProductSortOrder.newest;
                    });
                  },
                  child: const Text('Đặt lại', style: TextStyle(fontSize: 13)),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: AppColors.borderSubtleOf(context)),

          // Scrollable Filter Options
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              children: [
                // 1. Danh mục thiết bị
                _buildSectionTitle(context, 'Danh mục thiết bị'),
                const SizedBox(height: 10),
                categoriesAsync.when(
                  data: (categories) => Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: categories.map((cat) {
                      final isAll = cat.id == 1;
                      final isSelected = isAll
                          ? (_selectedCategoryId == null || _selectedCategoryId == 1)
                          : _selectedCategoryId == cat.id;
                      return _buildChip(
                        context: context,
                        label: cat.name,
                        isSelected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            _selectedCategoryId =
                                (isAll || !selected) ? null : cat.id;
                          });
                        },
                      );
                    }).toList(),
                  ),
                  loading: () => const SizedBox(
                    height: 36,
                    child: Center(child: LinearProgressIndicator(minHeight: 2)),
                  ),
                  error: (_, _) => const SizedBox.shrink(),
                ),
                const SizedBox(height: 20),

                // 2. Thương hiệu
                Row(
                  children: [
                    Expanded(
                      child: _buildSectionTitle(
                        context,
                        'Thương hiệu',
                        subtitle: 'Lọc theo hãng máy ảnh, ống kính và phụ kiện phổ biến',
                      ),
                    ),
                    if (_selectedBrand != null)
                      GestureDetector(
                        onTap: () => setState(() => _selectedBrand = null),
                        child: Text(
                          'Bỏ chọn',
                          style: TextStyle(fontSize: 12, color: AppColors.primaryOf(context)),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildChip(
                      context: context,
                      label: 'Tất cả hãng',
                      isSelected: _selectedBrand == null,
                      onSelected: (selected) {
                        if (selected) setState(() => _selectedBrand = null);
                      },
                    ),
                    ...brandOptions.map((brand) {
                      final isSelected = _selectedBrand == brand;
                      return _buildChip(
                        context: context,
                        label: brand,
                        isSelected: isSelected,
                        onSelected: (selected) {
                          setState(() => _selectedBrand = selected ? brand : null);
                        },
                      );
                    }),
                  ],
                ),
                const SizedBox(height: 20),

                // 3. Khoảng giá
                _buildSectionTitle(context, 'Khoảng giá'),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: PriceRangeFilter.values.map((range) {
                    return _buildChip(
                      context: context,
                      label: range.label,
                      isSelected: _selectedPriceRange == range,
                      onSelected: (selected) {
                        if (selected) setState(() => _selectedPriceRange = range);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),

                // 4. Sắp xếp
                _buildSectionTitle(context, 'Sắp xếp theo'),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: ProductSortOrder.values.map((sort) {
                    return _buildChip(
                      context: context,
                      label: sort.label,
                      isSelected: _selectedSortOrder == sort,
                      onSelected: (selected) async {
                        if (selected) {
                          setState(() => _selectedSortOrder = sort);
                          if (sort == ProductSortOrder.nearest) {
                            final pos = await ref
                                .read(userLocationProvider.notifier)
                                .refreshLocation();
                            if (pos == null && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Hãy cấp quyền định vị GPS để tìm thiết bị gần bạn nhất!',
                                  ),
                                  backgroundColor: AppColors.secondary,
                                ),
                              );
                            }
                          }
                        }
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),

          // Bottom Action Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surfaceOf(context),
              border: Border(top: BorderSide(color: AppColors.borderSubtleOf(context), width: 1)),
            ),
            child: SafeArea(
              child: SizedBox(
                width: double.infinity,
                height: 46,
                child: FilledButton(
                  onPressed: () {
                    ref.read(selectedCategoryProvider.notifier).setCategory(_selectedCategoryId);
                    final notifier = ref.read(productFilterProvider.notifier);
                    notifier.setBrand(_selectedBrand);
                    notifier.setPriceRange(_selectedPriceRange);
                    notifier.setSortOrder(_selectedSortOrder);
                    notifier.setPostType(null);
                    Navigator.pop(context);
                  },
                  child: const Text('Áp dụng bộ lọc', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
