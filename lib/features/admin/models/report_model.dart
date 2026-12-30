import '../../product/models/product.dart';
import '../../profile/models/user_profile.dart';

class ReportModel {
  final String id;
  final String productId;
  final String? reporterId;
  final String reason;
  final String? details;
  final String status; // pending, resolved, dismissed
  final DateTime createdAt;
  final ProductModel? product;
  final UserProfile? reporter;

  ReportModel({
    required this.id,
    required this.productId,
    this.reporterId,
    required this.reason,
    this.details,
    required this.status,
    required this.createdAt,
    this.product,
    this.reporter,
  });

  factory ReportModel.fromJson(Map<String, dynamic> json) {
    return ReportModel(
      id: json['id'] as String,
      productId: json['product_id'] as String? ?? '',
      reporterId: json['reporter_id'] as String?,
      reason: json['reason'] as String? ?? 'Nội dung vi phạm',
      details: json['details'] as String?,
      status: json['status'] as String? ?? 'pending',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
      product: json['products'] is Map<String, dynamic>
          ? ProductModel.fromJson(json['products'] as Map<String, dynamic>)
          : null,
      reporter: ((json['reporter'] ?? json['profiles']) is Map<String, dynamic>)
          ? UserProfile.fromJson(
              (json['reporter'] ?? json['profiles']) as Map<String, dynamic>)
          : null,
    );
  }
}
