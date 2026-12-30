import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/services/image_compress_service.dart';
import '../../../core/services/location_service.dart';
import '../../../core/utils/error_formatter.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/responsive_layout.dart';
import '../controllers/product_controller.dart';

class PostProductScreen extends ConsumerStatefulWidget {
  const PostProductScreen({super.key});

  @override
  ConsumerState<PostProductScreen> createState() => _PostProductScreenState();
}

class _PostProductScreenState extends ConsumerState<PostProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();

  final List<UploadImageItem> _selectedImages = [];
  int _selectedCategoryId = 2; // Default: Giáo trình
  String _selectedPostType = 'sell';
  bool _isFree = false;
  bool _isLoading = false;
  double? _latitude;
  double? _longitude;

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    try {
      final picker = ImagePicker();
      final pickedFiles = await picker.pickMultiImage();
      if (pickedFiles.isNotEmpty) {
        final List<UploadImageItem> newItems = [];
        for (final xFile in pickedFiles) {
          if (_selectedImages.length + newItems.length < 5) {
            final rawBytes = await xFile.readAsBytes();
            final bytes = await ImageCompressService.compressImageBytes(
              rawBytes,
            );
            newItems.add(UploadImageItem(bytes: bytes, name: xFile.name));
          }
        }
        setState(() {
          _selectedImages.addAll(newItems);
        });
      }
    } catch (e) {
      debugPrint('Lỗi chọn ảnh: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(ErrorFormatter.format(e)),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return;
      }

      final position = await Geolocator.getCurrentPosition();
      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
        if (_locationController.text.isEmpty) {
          _locationController.text = 'Vị trí hiện tại (GPS)';
        }
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đã lấy vị trí GPS thành công!'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Không thể lấy vị trí hiện tại. Vui lòng cấp quyền vị trí hoặc nhập địa chỉ thủ công!',
            ),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _showCampusLocationPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardColorOf(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.75,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.cardColorOf(context),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.borderSubtleOf(context),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.school_outlined,
                  color: AppColors.primaryOf(context),
                  size: 22,
                ),
                const SizedBox(width: 8),
                Text(
                  'Chọn Cơ sở / KTX Đại học Huế',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimaryOf(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Gán nhanh tọa độ chuẩn xác của trường để người mua dễ tìm thấy đồ gần họ',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textMutedOf(context),
              ),
            ),
            const SizedBox(height: 10),
            Divider(height: 1, color: AppColors.borderSubtleOf(context)),
            Expanded(
              child: ListView.separated(
                itemCount: LocationService.hueCampuses.length,
                separatorBuilder: (context, index) => Divider(
                  height: 1,
                  color: AppColors.borderSubtleOf(context),
                ),
                itemBuilder: (context, index) {
                  final campus = LocationService.hueCampuses[index];
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primaryTintOf(context),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.location_on,
                        color: AppColors.primaryOf(context),
                        size: 20,
                      ),
                    ),
                    title: Text(
                      campus.name,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13.5,
                        color: AppColors.textPrimaryOf(context),
                      ),
                    ),
                    subtitle: Text(
                      '${campus.address} • ${campus.zone}',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSecondaryOf(context),
                      ),
                    ),
                    onTap: () {
                      setState(() {
                        _locationController.text = campus.shortName;
                        _latitude = campus.latitude;
                        _longitude = campus.longitude;
                      });
                      Navigator.pop(ctx);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedImages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng chọn ít nhất 1 ảnh sản phẩm'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final price = _isFree
        ? 0.0
        : Formatters.parseVndPrice(_priceController.text);
    if (price == null) return;

    setState(() => _isLoading = true);
    try {
      await ref
          .read(productControllerProvider)
          .createProduct(
            title: _titleController.text,
            description: _descriptionController.text,
            categoryId: _selectedCategoryId,
            price: price,
            isFree: _isFree,
            postType: _selectedPostType,
            images: _selectedImages,
            latitude: _latitude,
            longitude: _longitude,
            locationName: _locationController.text.isNotEmpty
                ? _locationController.text
                : 'Khuôn viên trường',
          );

      ref.invalidate(productsProvider);
      ref.invalidate(myProductsProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đăng tin thành công!'),
            backgroundColor: AppColors.success,
          ),
        );

        _titleController.clear();
        _priceController.clear();
        _descriptionController.clear();
        _locationController.clear();
        setState(() {
          _selectedImages.clear();
          _isFree = false;
          _selectedPostType = 'sell';
          _latitude = null;
          _longitude = null;
        });
      }
    } catch (e) {
      debugPrint('Lỗi đăng tin chi tiết: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(ErrorFormatter.format(e)),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Đăng tin trao đổi đồ')),
      body: ResponsiveCenterBox(
        maxWidth: 720,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Photos section
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceOf(context),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.borderSubtleOf(context),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(
                        text: TextSpan(
                          text: 'Hình ảnh sản phẩm (Tối đa 5 ảnh) ',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: AppColors.textPrimaryOf(context),
                          ),
                          children: const [
                            TextSpan(
                              text: '*',
                              style: TextStyle(color: AppColors.error),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 84,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            InkWell(
                              onTap: _pickImages,
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                width: 84,
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: AppColors.primaryOf(context),
                                    width: 1.2,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                  color: AppColors.primaryTintOf(context),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.add_a_photo_outlined,
                                      color: AppColors.primaryOf(context),
                                      size: 24,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Thêm ảnh',
                                      style: TextStyle(
                                        color: AppColors.primaryOf(context),
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            ..._selectedImages.asMap().entries.map((entry) {
                              final index = entry.key;
                              final item = entry.value;
                              return Stack(
                                children: [
                                  Container(
                                    width: 84,
                                    margin: const EdgeInsets.only(right: 8),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: AppColors.borderSubtleOf(
                                          context,
                                        ),
                                      ),
                                      image: DecorationImage(
                                        image: MemoryImage(item.bytes),
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    top: 4,
                                    right: 12,
                                    child: GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _selectedImages.removeAt(index);
                                        });
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(2),
                                        decoration: const BoxDecoration(
                                          color: Colors.black54,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.close,
                                          size: 14,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            }),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Details section
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceOf(context),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.borderSubtleOf(context),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Loại bài viết / Mục đích *',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimaryOf(context),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildPostTypeChoice(
                              code: 'sell',
                              label: 'Cần bán',
                              icon: Icons.sell_outlined,
                              color: AppColors.primaryOf(context),
                              bg: AppColors.primaryTintOf(context),
                            ),
                            const SizedBox(width: 8),
                            _buildPostTypeChoice(
                              code: 'buy',
                              label: 'Cần tìm / Cần mua',
                              icon: Icons.search_rounded,
                              color: const Color(0xFFD97706),
                              bg: isDark
                                  ? const Color(0x26F59E0B)
                                  : const Color(0xFFFEF3C7),
                            ),
                            const SizedBox(width: 8),
                            _buildPostTypeChoice(
                              code: 'sos',
                              label: '🆘 Cầu cứu (SOS)',
                              icon: Icons.emergency_rounded,
                              color: AppColors.errorOf(context),
                              bg: AppColors.errorBgOf(context),
                            ),
                            const SizedBox(width: 8),
                            _buildPostTypeChoice(
                              code: 'giveaway',
                              label: 'Tặng 0đ',
                              icon: Icons.volunteer_activism_rounded,
                              color: const Color(0xFF059669),
                              bg: isDark
                                  ? const Color(0x2610B981)
                                  : const Color(0xFFD1FAE5),
                            ),
                            const SizedBox(width: 8),
                            _buildPostTypeChoice(
                              code: 'lost_found',
                              label: 'Tìm đồ rơi',
                              icon: Icons.campaign_rounded,
                              color: const Color(0xFF0F766E),
                              bg: isDark
                                  ? const Color(0x2614B8A6)
                                  : const Color(0xFFCCFBF1),
                            ),
                          ],
                        ),
                      ),
                      if (_selectedPostType == 'sos') ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.errorBgOf(context),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppColors.errorOf(context)
                                  .withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.emergency_rounded,
                                size: 16,
                                color: AppColors.errorOf(context),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'Tin cầu cứu sẽ được gắn nhãn đỏ khẩn cấp trên trang chủ để sinh viên xung quanh nhận thông báo và hỗ trợ bạn ngay!',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.errorOf(context),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _titleController,
                        maxLength: 100,
                        decoration: const InputDecoration(
                          label: Text.rich(
                            TextSpan(
                              text: 'Tiêu đề tin đăng ',
                              children: [
                                TextSpan(
                                  text: '*',
                                  style: TextStyle(color: AppColors.error),
                                ),
                              ],
                            ),
                          ),
                          hintText: 'VD: Giáo trình Giải tích 1 còn mới 95%',
                          counterText: '',
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Vui lòng nhập tiêu đề';
                          }
                          if (val.trim().length < 5) {
                            return 'Tiêu đề tối thiểu 5 ký tự';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      categoriesAsync.when(
                        data: (categories) {
                          final validCats = categories
                              .where((c) => c.id > 1 && c.id != 6)
                              .toList();
                          return DropdownButtonFormField<int>(
                            initialValue: _selectedCategoryId,
                            decoration: const InputDecoration(
                              label: Text.rich(
                                TextSpan(
                                  text: 'Danh mục ',
                                  children: [
                                    TextSpan(
                                      text: '*',
                                      style: TextStyle(color: AppColors.error),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            items: validCats.map((cat) {
                              return DropdownMenuItem(
                                value: cat.id,
                                child: Text(
                                  cat.name,
                                  style: const TextStyle(fontSize: 14),
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null)
                                setState(() => _selectedCategoryId = val);
                            },
                          );
                        },
                        loading: () => const LinearProgressIndicator(),
                        error: (err, stack) => const SizedBox.shrink(),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _priceController,
                              enabled: !_isFree,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                label: const Text.rich(
                                  TextSpan(
                                    text: 'Giá bán (VNĐ) ',
                                    children: [
                                      TextSpan(
                                        text: '*',
                                        style: TextStyle(
                                          color: AppColors.error,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                hintText: _isFree ? '0 đ' : '50000',
                                suffixText: 'đ',
                              ),
                              validator: (value) {
                                if (_isFree) return null;
                                if (value == null || value.trim().isEmpty) {
                                  return 'Vui lòng nhập giá bán';
                                }
                                if (Formatters.parseVndPrice(value) == null) {
                                  return 'Giá không hợp lệ';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Row(
                            children: [
                              Switch(
                                value: _isFree,
                                activeThumbColor: AppColors.successOf(context),
                                onChanged: (val) {
                                  setState(() {
                                    _isFree = val;
                                    if (val) _priceController.clear();
                                  });
                                },
                              ),
                              Text(
                                'Tặng 0đ',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                  color: AppColors.textPrimaryOf(context),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _locationController,
                        maxLength: 120,
                        decoration: InputDecoration(
                          labelText: 'Địa điểm giao dịch',
                          hintText: 'KTX khu A, Cổng trường (Mặc định: Khuôn viên trường)',
                          counterText: '',
                          prefixIcon: const Icon(
                            Icons.location_on_outlined,
                            size: 20,
                          ),
                          suffixIcon: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: Icon(
                                  Icons.school_outlined,
                                  color: AppColors.primaryOf(context),
                                  size: 20,
                                ),
                                tooltip: 'Chọn cơ sở ĐH Huế',
                                onPressed: _showCampusLocationPicker,
                              ),
                              IconButton(
                                icon: Icon(
                                  Icons.my_location,
                                  color: AppColors.primaryOf(context),
                                  size: 20,
                                ),
                                tooltip: 'Lấy vị trí GPS hiện tại',
                                onPressed: _getCurrentLocation,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _descriptionController,
                        maxLines: 4,
                        maxLength: 1000,
                        decoration: const InputDecoration(
                          labelText: 'Mô tả chi tiết sản phẩm',
                          hintText: 'Tình trạng sách/đồ, có ghi chú hay trầy xước gì không...',
                          alignLabelWithHint: true,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                FilledButton(
                  onPressed: _isLoading ? null : _handleSubmit,
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Đăng tin ngay'),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPostTypeChoice({
    required String code,
    required String label,
    required IconData icon,
    required Color color,
    required Color bg,
  }) {
    final isSelected = _selectedPostType == code;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () {
        setState(() {
          _selectedPostType = code;
          if (code == 'giveaway' || code == 'sos') {
            _isFree = true;
            _priceController.clear();
          }
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6.5),
        decoration: BoxDecoration(
          color: isSelected ? bg : AppColors.surfaceOf(context),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? color : AppColors.borderSubtleOf(context),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: isSelected ? color : AppColors.textSecondaryOf(context),
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? color : AppColors.textSecondaryOf(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
