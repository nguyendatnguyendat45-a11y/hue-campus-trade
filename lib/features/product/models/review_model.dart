import '../../profile/models/user_profile.dart';

class ReviewModel {
  final String id;
  final String sellerId;
  final String reviewerId;
  final String? productId;
  final int rating; // 1 -> 5 sao
  final String comment;
  final DateTime createdAt;
  final UserProfile? reviewer;

  ReviewModel({
    required this.id,
    required this.sellerId,
    required this.reviewerId,
    this.productId,
    required this.rating,
    required this.comment,
    required this.createdAt,
    this.reviewer,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'] as String? ?? '',
      sellerId: json['seller_id'] as String? ?? '',
      reviewerId: json['reviewer_id'] as String? ?? '',
      productId: json['product_id'] as String?,
      rating: (json['rating'] as num?)?.toInt() ?? 5,
      comment: json['comment'] as String? ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String) ?? DateTime.now()
          : DateTime.now(),
      reviewer: json['profiles'] != null
          ? UserProfile.fromJson(json['profiles'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'seller_id': sellerId,
      'reviewer_id': reviewerId,
      'product_id': productId,
      'rating': rating,
      'comment': comment,
    };
  }
}
