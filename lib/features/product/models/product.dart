import '../../profile/models/user_profile.dart';

enum PostType {
  sell('sell', 'Cần bán', 'Thanh lý giáo trình, đồ dùng không dùng'),
  buy('buy', 'Cần mua', 'Tìm mua sách, linh kiện, phụ kiện cần gấp'),
  giveaway('giveaway', 'Tặng 0đ', 'Cho tặng sách vở, đồ dùng miễn phí'),
  sos('sos', 'Cầu cứu / SOS', 'Hỗ trợ khẩn cấp, mượn đồ thi, cứu hộ xe'),
  lostFound('lost_found', 'Tìm đồ rơi', 'Tìm đồ thất lạc, nhặt được đồ rơi');

  final String code;
  final String label;
  final String description;

  const PostType(this.code, this.label, this.description);

  static PostType fromCode(String? code) {
    switch (code) {
      case 'buy':
        return PostType.buy;
      case 'giveaway':
        return PostType.giveaway;
      case 'sos':
        return PostType.sos;
      case 'lost_found':
        return PostType.lostFound;
      case 'sell':
      default:
        return PostType.sell;
    }
  }
}

class ProductModel {
  final String id;
  final String sellerId;
  final int categoryId;
  final String title;
  final String? description;
  final double price;
  final bool isFree;
  final String postType; // 'sell', 'buy', 'giveaway', 'sos', 'lost_found'
  final List<String> images;
  final String status; // 'available', 'reserved', 'sold', 'hidden'
  final double? latitude;
  final double? longitude;
  final String? locationName;
  final DateTime createdAt;
  final UserProfile? seller;

  ProductModel({
    required this.id,
    required this.sellerId,
    required this.categoryId,
    required this.title,
    this.description,
    required this.price,
    this.isFree = false,
    this.postType = 'sell',
    required this.images,
    this.status = 'available',
    this.latitude,
    this.longitude,
    this.locationName,
    required this.createdAt,
    this.seller,
  });

  bool get isAvailable => status == 'available';
  bool get isReserved => status == 'reserved';
  bool get isSold => status == 'sold';
  bool get isHidden => status == 'hidden';

  PostType get postTypeEnum => PostType.fromCode(postType);
  bool get isSell => postType == 'sell';
  bool get isBuy => postType == 'buy';
  bool get isGiveaway => postType == 'giveaway' || isFree;
  bool get isSos => postType == 'sos';
  bool get isLostFound => postType == 'lost_found';

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final rawIsFree = json['is_free'] as bool? ?? false;
    final rawPostType = json['post_type'] as String?;

    return ProductModel(
      id: json['id'] as String,
      sellerId: json['seller_id'] as String,
      categoryId: json['category_id'] as int? ?? 1,
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      isFree: rawIsFree,
      postType: rawPostType ?? (rawIsFree ? 'giveaway' : 'sell'),
      images: json['images'] != null
          ? List<String>.from(json['images'] as List)
          : <String>[],
      status: json['status'] as String? ?? 'available',
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      locationName: json['location_name'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String) ?? DateTime.now()
          : DateTime.now(),
      seller: json['profiles'] != null
          ? UserProfile.fromJson(json['profiles'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'seller_id': sellerId,
      'category_id': categoryId,
      'title': title,
      'description': description,
      'price': price,
      'is_free': isFree,
      'post_type': postType,
      'images': images,
      'status': status,
      'latitude': latitude,
      'longitude': longitude,
      'location_name': locationName,
    };
  }
}
