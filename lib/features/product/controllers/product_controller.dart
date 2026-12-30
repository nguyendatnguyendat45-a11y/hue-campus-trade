import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/services/image_compress_service.dart';
import '../../../core/services/location_service.dart';
import '../../../core/utils/formatters.dart';
import '../../auth/controllers/auth_controller.dart';
import '../models/category.dart';
import '../models/product.dart';
import '../models/review_model.dart';

class UploadImageItem {
  final Uint8List bytes;
  final String name;

  const UploadImageItem({
    required this.bytes,
    required this.name,
  });
}

enum PriceRangeFilter {
  all('Tất cả mức giá'),
  free('Tặng 0đ'),
  under2m('Dưới 2 triệu'),
  from2mTo10m('2 - 10 triệu'),
  from10mTo25m('10 - 25 triệu'),
  over25m('Trên 25 triệu');

  final String label;
  const PriceRangeFilter(this.label);
}

enum ProductSortOrder {
  newest('Mới nhất'),
  nearest('Gần tôi nhất'),
  priceAsc('Giá tăng dần'),
  priceDesc('Giá giảm dần');

  final String label;
  const ProductSortOrder(this.label);
}

class ProductFilter {
  static const List<String> popularBrands = [
    'Canon',
    'Sony',
    'Fujifilm',
    'Nikon',
    'Sigma',
    'Tamron',
    'DJI',
  ];

  final String? brand;
  final PriceRangeFilter priceRange;
  final ProductSortOrder sortOrder;
  final String? postType;

  const ProductFilter({
    this.brand,
    this.priceRange = PriceRangeFilter.all,
    this.sortOrder = ProductSortOrder.newest,
    this.postType,
  });

  ProductFilter copyWith({
    String? Function()? brand,
    PriceRangeFilter? priceRange,
    ProductSortOrder? sortOrder,
    String? Function()? postType,
  }) {
    return ProductFilter(
      brand: brand != null ? brand() : this.brand,
      priceRange: priceRange ?? this.priceRange,
      sortOrder: sortOrder ?? this.sortOrder,
      postType: postType != null ? postType() : this.postType,
    );
  }

  bool get hasActiveFilter =>
      (brand != null && brand!.trim().isNotEmpty) ||
      priceRange != PriceRangeFilter.all ||
      sortOrder != ProductSortOrder.newest ||
      (postType != null && postType!.isNotEmpty);

  int get activeFilterCount {
    int count = 0;
    if (brand != null && brand!.trim().isNotEmpty) count++;
    if (priceRange != PriceRangeFilter.all) count++;
    if (sortOrder != ProductSortOrder.newest) count++;
    if (postType != null && postType!.isNotEmpty) count++;
    return count;
  }
}

class ProductFilterNotifier extends Notifier<ProductFilter> {
  @override
  ProductFilter build() => const ProductFilter();

  void setBrand(String? brand) {
    state = state.copyWith(brand: () => brand);
  }

  void setPriceRange(PriceRangeFilter range) {
    state = state.copyWith(priceRange: range);
  }

  void setSortOrder(ProductSortOrder sort) {
    state = state.copyWith(sortOrder: sort);
  }

  void setPostType(String? postType) {
    state = state.copyWith(postType: () => postType);
  }

  void reset() {
    state = const ProductFilter();
  }
}

final productFilterProvider =
    NotifierProvider<ProductFilterNotifier, ProductFilter>(ProductFilterNotifier.new);

final categoriesProvider = FutureProvider<List<CategoryModel>>((ref) async {
  final client = ref.watch(supabaseClientProvider);
  try {
    final response = await client
        .from('categories')
        .select()
        .order('id', ascending: true);
    final list = (response as List)
        .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
        .toList();
    if (list.isNotEmpty) return list;
  } catch (_) {}

  return [
    CategoryModel(id: 1, name: 'Tất cả'),
    CategoryModel(id: 2, name: 'Giáo trình & Sách'),
    CategoryModel(id: 3, name: 'Đồ điện tử / Phụ kiện'),
    CategoryModel(id: 4, name: 'Đồ phòng trọ'),
    CategoryModel(id: 5, name: 'Dụng cụ học tập'),
    CategoryModel(id: 6, name: 'Tặng 0đ'),
  ];
});

class SelectedCategoryNotifier extends Notifier<int?> {
  @override
  int? build() => null;
  void setCategory(int? id) => state = id;
}

final selectedCategoryProvider =
    NotifierProvider<SelectedCategoryNotifier, int?>(SelectedCategoryNotifier.new);

class SelectedPostTypeNotifier extends Notifier<String?> {
  @override
  String? build() => null;
  void setPostType(String? type) => state = type;
}

final selectedPostTypeProvider =
    NotifierProvider<SelectedPostTypeNotifier, String?>(SelectedPostTypeNotifier.new);

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';
  void setSearch(String query) => state = query;
}

final searchQueryProvider =
    NotifierProvider<SearchQueryNotifier, String>(SearchQueryNotifier.new);

final productsProvider = FutureProvider<List<ProductModel>>((ref) async {
  final client = ref.watch(supabaseClientProvider);
  final categoryId = ref.watch(selectedCategoryProvider);
  final selectedPostType = ref.watch(selectedPostTypeProvider);
  final search = ref.watch(searchQueryProvider);
  final filter = ref.watch(productFilterProvider);
  final userPos = ref.watch(userLocationProvider);

  var query = client.from('products').select('*, profiles:product_seller(*)');

  // Không hiển thị tin tạm ẩn trên Chợ chung
  query = query.neq('status', 'hidden');

  if (categoryId != null && categoryId > 1) {
    if (categoryId == 6) {
      query = query.eq('is_free', true);
    } else {
      query = query.eq('category_id', categoryId);
    }
  }

  if (search.trim().isNotEmpty) {
    query = query.ilike('title', '%${search.trim()}%');
  }

  final response = await query.order('created_at', ascending: false);
  var list = (response as List)
      .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
      .toList();

  // 0. Lọc theo loại bài viết (post_type)
  if (selectedPostType != null && selectedPostType.isNotEmpty) {
    list = list.where((p) => p.postType == selectedPostType).toList();
  }
  if (filter.postType != null && filter.postType!.isNotEmpty) {
    list = list.where((p) => p.postType == filter.postType).toList();
  }

  // 1. Lọc theo thương hiệu (Canon, Sony, Fujifilm, Nikon, Sigma, Tamron, DJI, Khác)
  if (filter.brand != null && filter.brand!.trim().isNotEmpty) {
    final brandQuery = filter.brand!.trim().toLowerCase();
    if (brandQuery == 'khác') {
      list = list.where((p) {
        final text = '${p.title} ${p.description ?? ''}'.toLowerCase();
        return !ProductFilter.popularBrands
            .any((b) => text.contains(b.toLowerCase()));
      }).toList();
    } else {
      list = list.where((p) {
        final text = '${p.title} ${p.description ?? ''}'.toLowerCase();
        return text.contains(brandQuery);
      }).toList();
    }
  }

  // 2. Lọc theo khoảng giá
  switch (filter.priceRange) {
    case PriceRangeFilter.free:
      list = list.where((p) => p.isFree || p.price == 0).toList();
      break;
    case PriceRangeFilter.under2m:
      list = list.where((p) => !p.isFree && p.price > 0 && p.price < 2000000).toList();
      break;
    case PriceRangeFilter.from2mTo10m:
      list = list.where((p) => p.price >= 2000000 && p.price <= 10000000).toList();
      break;
    case PriceRangeFilter.from10mTo25m:
      list = list.where((p) => p.price > 10000000 && p.price <= 25000000).toList();
      break;
    case PriceRangeFilter.over25m:
      list = list.where((p) => p.price > 25000000).toList();
      break;
    case PriceRangeFilter.all:
      break;
  }

  // 3. Sắp xếp kết quả
  switch (filter.sortOrder) {
    case ProductSortOrder.newest:
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      break;
    case ProductSortOrder.nearest:
      if (userPos != null) {
        list.sort((a, b) {
          final distA = LocationService.calculateDistance(
                lat1: userPos.latitude,
                lon1: userPos.longitude,
                lat2: a.latitude,
                lon2: a.longitude,
              ) ??
              99999999.0;
          final distB = LocationService.calculateDistance(
                lat1: userPos.latitude,
                lon1: userPos.longitude,
                lat2: b.latitude,
                lon2: b.longitude,
              ) ??
              99999999.0;
          return distA.compareTo(distB);
        });
      } else {
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      }
      break;
    case ProductSortOrder.priceAsc:
      list.sort((a, b) => a.price.compareTo(b.price));
      break;
    case ProductSortOrder.priceDesc:
      list.sort((a, b) => b.price.compareTo(a.price));
      break;
  }

  return list;
});

final myProductsProvider = FutureProvider<List<ProductModel>>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return [];

  final client = ref.watch(supabaseClientProvider);

  final response = await client
      .from('products')
      .select('*, profiles:product_seller(*)')
      .eq('seller_id', userId)
      .order('created_at', ascending: false);

  return (response as List)
      .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
      .toList();
});

final savedProductsProvider = FutureProvider<List<ProductModel>>((ref) async {
  final savedIds = ref.watch(savedProductIdsProvider);
  if (savedIds.isEmpty) return [];

  final client = ref.watch(supabaseClientProvider);
  final response = await client
      .from('products')
      .select('*, profiles:product_seller(*)')
      .inFilter('id', savedIds)
      .order('created_at', ascending: false);

  return (response as List)
      .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
      .toList();
});

final sellerReviewsProvider =
    FutureProvider.family<List<ReviewModel>, String>((ref, sellerId) async {
  final client = ref.watch(supabaseClientProvider);
  try {
    final response = await client
        .from('reviews')
        .select('*, profiles:review_author(*)')
        .eq('seller_id', sellerId)
        .order('created_at', ascending: false);

    return (response as List)
        .map((e) => ReviewModel.fromJson(e as Map<String, dynamic>))
        .toList();
  } catch (_) {
    return [];
  }
});

class ProductController {
  final SupabaseClient _client;

  ProductController(this._client);

  Future<String> uploadImageBytes({
    required Uint8List bytes,
    required String originalFileName,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw const AuthException('Vui lòng đăng nhập để thực hiện thao tác này');
    }

    const maxBytes = 15 * 1024 * 1024; // Hỗ trợ ảnh gốc lên đến 15MB
    if (bytes.lengthInBytes > maxBytes) {
      throw const StorageException(
        'Ảnh vượt quá dung lượng tối đa 15MB. Vui lòng chọn ảnh nhẹ hơn!',
      );
    }

    // Tự động nén ảnh qua ImageCompressService để tối ưu dung lượng (chất lượng 80%, cạnh tối đa 1200px)
    final uploadBytes = await ImageCompressService.compressImageBytes(bytes);
    final wasCompressedToJpeg = !identical(uploadBytes, bytes);

    // Lấy phần mở rộng an toàn từ tên file gốc (chỉ cho phép jpg/png/webp/gif)
    String fileExt = 'jpg';
    if (!wasCompressedToJpeg && originalFileName.contains('.')) {
      final candidate = originalFileName.split('.').last.toLowerCase().trim();
      final normalized = candidate == 'jpeg' ? 'jpg' : candidate;
      if (const {'jpg', 'png', 'webp', 'gif'}.contains(normalized)) {
        fileExt = normalized;
      }
    }

    // Xác định Content-Type chuẩn
    String contentType = 'image/jpeg';
    if (fileExt == 'png') contentType = 'image/png';
    if (fileExt == 'webp') contentType = 'image/webp';
    if (fileExt == 'gif') contentType = 'image/gif';

    final safeTimestamp = DateTime.now().millisecondsSinceEpoch;
    final safeMicro = DateTime.now().microsecond;
    final fileName = '${user.id}_${safeTimestamp}_$safeMicro.$fileExt';
    final filePath = 'products/$fileName';

    await _client.storage.from('product-images').uploadBinary(
          filePath,
          uploadBytes,
          fileOptions: FileOptions(
            contentType: contentType,
            cacheControl: '3600',
            upsert: true,
          ),
        );

    final imageUrl =
        _client.storage.from('product-images').getPublicUrl(filePath);
    return imageUrl;
  }

  Future<void> createProduct({
    required String title,
    required String description,
    required int categoryId,
    required double price,
    required bool isFree,
    String postType = 'sell',
    required List<UploadImageItem> images,
    double? latitude,
    double? longitude,
    String? locationName,
  }) async {
    final normalizedPrice = isFree ? 0.0 : price;
    if (!Formatters.isStorableVndPrice(normalizedPrice)) {
      throw ArgumentError('Giá không hợp lệ');
    }
     final user = _client.auth.currentUser;
    if (user == null) {
      throw const AuthException('Vui lòng đăng nhập để thực hiện đăng tin');
    }

    final List<String> imageUrls = [];
    for (final img in images) {
      final url = await uploadImageBytes(
        bytes: img.bytes,
        originalFileName: img.name,
      );
      imageUrls.add(url);
    }

    await _client.from('products').insert({
      'seller_id': user.id,
      'category_id': categoryId,
      'title': title.trim(),
      'description': description.trim(),
      'price': normalizedPrice,
      'is_free': isFree,
      'post_type': postType,
      'images': imageUrls,
      'status': 'available',
      'latitude': latitude,
      'longitude': longitude,
      'location_name': locationName?.trim(),
    });
  }

  Future<void> updateProductStatus({
    required String productId,
    required String newStatus,
  }) async {
    await _client.from('products').update({
      'status': newStatus,
    }).eq('id', productId);
  }

  Future<void> deleteProduct(String productId) async {
    await _client.from('products').delete().eq('id', productId);
  }

  Future<void> reportProduct({
    required String productId,
    required String reason,
    String? details,
  }) async {
    final user = _client.auth.currentUser;
    await _client.from('reports').insert({
      'product_id': productId,
      'reporter_id': user?.id,
      'reason': reason,
      'details': details,
      'status': 'pending',
    });
  }

  Future<void> submitReview({
    required String sellerId,
    required String? productId,
    required int rating,
    required String comment,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw const AuthException('Vui lòng đăng nhập để gửi đánh giá');
    }
    if (user.id == sellerId) {
      throw const AuthException('Bạn không thể tự đánh giá chính mình');
    }

    try {
      await _client.from('reviews').insert({
        'seller_id': sellerId,
        'reviewer_id': user.id,
        'product_id': productId,
        'rating': rating,
        'comment': comment.trim(),
      });
    } on PostgrestException catch (e) {
      if (e.code == '23505' ||
          e.message.toLowerCase().contains('unique_reviewer_product')) {
        throw Exception('Bạn đã đánh giá sản phẩm này rồi!');
      }
      rethrow;
    }
  }

}

final productControllerProvider = Provider<ProductController>((ref) {
  return ProductController(ref.watch(supabaseClientProvider));
});

