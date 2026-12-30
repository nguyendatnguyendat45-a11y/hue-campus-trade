import 'package:flutter_test/flutter_test.dart';
import 'package:hue_campus_trade/features/admin/models/report_model.dart';

void main() {
  group('ReportModel Serialization Tests', () {
    test('parses json with nested products and profiles successfully', () {
      final json = {
        'id': 'rep-123',
        'product_id': 'prod-456',
        'reporter_id': 'user-789',
        'reason': 'Hàng giả, gian lận',
        'details': 'Người này bán tài liệu thi giả',
        'status': 'pending',
        'created_at': '2026-11-25T10:00:00Z',
        'products': {
          'id': 'prod-456',
          'seller_id': 'seller-111',
          'category_id': 2,
          'title': 'Giáo trình Triết học Mác - Lênin',
          'price': 45000,
          'is_free': false,
          'images': ['https://example.com/image.jpg'],
          'status': 'available',
          'created_at': '2026-11-25T09:00:00Z',
          'profiles': {
            'id': 'seller-111',
            'email': 'seller@hueuni.edu.vn',
            'full_name': 'Nguyễn Văn B',
            'student_id': '20T1020001',
            'university': 'Đại học Khoa học - ĐH Huế',
            'role': 'student',
            'is_banned': false,
          },
        },
        'reporter': {
          'id': 'user-789',
          'email': 'reporter@hueuni.edu.vn',
          'full_name': 'Trần Thị C',
          'student_id': '21T1020002',
          'university': 'Đại học Sư phạm - ĐH Huế',
          'role': 'student',
          'is_banned': false,
        },
      };

      final report = ReportModel.fromJson(json);

      expect(report.id, 'rep-123');
      expect(report.productId, 'prod-456');
      expect(report.reporterId, 'user-789');
      expect(report.reason, 'Hàng giả, gian lận');
      expect(report.details, 'Người này bán tài liệu thi giả');
      expect(report.status, 'pending');
      expect(report.product, isNotNull);
      expect(report.product!.title, 'Giáo trình Triết học Mác - Lênin');
      expect(report.product!.seller, isNotNull);
      expect(report.product!.seller!.fullName, 'Nguyễn Văn B');
      expect(report.reporter, isNotNull);
      expect(report.reporter!.fullName, 'Trần Thị C');
    });

    test('handles missing optional fields and null reporter gracefully', () {
      final json = {
        'id': 'rep-999',
        'product_id': 'prod-888',
        'reason': 'Spam quảng cáo',
        'created_at': '2026-11-25T11:00:00Z',
      };

      final report = ReportModel.fromJson(json);

      expect(report.id, 'rep-999');
      expect(report.productId, 'prod-888');
      expect(report.reporterId, isNull);
      expect(report.reason, 'Spam quảng cáo');
      expect(report.details, isNull);
      expect(report.status, 'pending');
      expect(report.product, isNull);
      expect(report.reporter, isNull);
    });
  });
}
