import '../../product/models/product.dart';
import '../../profile/models/user_profile.dart';

class ChatRoomModel {
  final String id;
  final String productId;
  final String buyerId;
  final String sellerId;
  final DateTime updatedAt;
  final ProductModel? product;
  final UserProfile? otherUser;
  final String? lastMessage;

  ChatRoomModel({
    required this.id,
    required this.productId,
    required this.buyerId,
    required this.sellerId,
    required this.updatedAt,
    this.product,
    this.otherUser,
    this.lastMessage,
  });

  factory ChatRoomModel.fromJson(Map<String, dynamic> json, String currentUserId) {
    final buyer = json['buyer'] != null ? UserProfile.fromJson(json['buyer']) : null;
    final seller = json['seller'] != null ? UserProfile.fromJson(json['seller']) : null;
    final otherUser = currentUserId == json['buyer_id'] ? seller : buyer;

    return ChatRoomModel(
      id: json['id'] as String,
      productId: json['product_id'] as String,
      buyerId: json['buyer_id'] as String,
      sellerId: json['seller_id'] as String,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String) ?? DateTime.now()
          : DateTime.now(),
      product: json['products'] != null
          ? ProductModel.fromJson(json['products'] as Map<String, dynamic>)
          : null,
      otherUser: otherUser,
    );
  }
}
