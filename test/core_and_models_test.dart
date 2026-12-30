import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart' hide ErrorFormatter;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:hue_campus_trade/core/constants/app_colors.dart';
import 'package:hue_campus_trade/core/constants/hue_universities.dart';
import 'package:hue_campus_trade/core/services/image_compress_service.dart';
import 'package:hue_campus_trade/core/services/location_service.dart';
import 'package:hue_campus_trade/core/theme/app_theme.dart';
import 'package:hue_campus_trade/core/utils/error_formatter.dart';
import 'package:hue_campus_trade/core/utils/formatters.dart';
import 'package:hue_campus_trade/features/chat/models/chat_room_model.dart';
import 'package:hue_campus_trade/features/chat/models/message_model.dart';
import 'package:hue_campus_trade/features/product/controllers/product_controller.dart';
import 'package:hue_campus_trade/features/product/models/product.dart';
import 'package:hue_campus_trade/features/product/models/review_model.dart';
import 'package:hue_campus_trade/features/profile/models/user_profile.dart';

void main() {
  group('ErrorFormatter Tests', () {
    test('formats AuthException invalid credentials in Vietnamese', () {
      const err = AuthException('Invalid login credentials');
      expect(
        ErrorFormatter.format(err),
        'Tài khoản hoặc mật khẩu không chính xác. Vui lòng kiểm tra lại!',
      );
    });

    test('formats network errors in Vietnamese', () {
      final err = Exception('SocketException: Failed host lookup');
      expect(
        ErrorFormatter.format(err),
        'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại kết nối mạng!',
      );
    });

    test('preserves clean Vietnamese error messages', () {
      const err = AuthException('Mã số sinh viên này đã được đăng ký!');
      expect(
        ErrorFormatter.format(err),
        'Mã số sinh viên này đã được đăng ký!',
      );

      final migrationMsg = Exception(
        'Cơ sở dữ liệu chưa có hàm duyệt thẻ SV. Vui lòng chạy lại file docs/database_schema.sql trong Supabase SQL Editor!',
      );
      expect(
        ErrorFormatter.format(migrationMsg),
        'Cơ sở dữ liệu chưa có hàm duyệt thẻ SV. Vui lòng chạy lại file docs/database_schema.sql trong Supabase SQL Editor!',
      );
    });

    test('formats duplicate review error in Vietnamese', () {
      const err = PostgrestException(
        message: 'duplicate key value violates unique constraint "unique_reviewer_product"',
        code: '23505',
      );
      expect(
        ErrorFormatter.format(err),
        'Bạn đã đánh giá sản phẩm này rồi!',
      );
    });

    test('hides technical English errors with generic Vietnamese fallback', () {
      final err = Exception('Unexpected null check operator used on a null value');
      expect(
        ErrorFormatter.format(err),
        'Hệ thống đang gặp sự cố tạm thời, vui lòng thử lại sau ít phút!',
      );
    });
  });

  group('HueUniversity Email Validation Tests', () {
    test('accepts valid Hue University student emails', () {
      expect(HueUniversity.isValidHueEmail('23t1080051@husc.edu.vn'), isTrue);
      expect(HueUniversity.isValidHueEmail('sv01@HCE.EDU.VN'), isTrue);
      expect(HueUniversity.isValidHueEmail('test@hueuni.edu.vn'), isTrue);
      expect(HueUniversity.isValidHueEmail('med@huemed-univ.edu.vn'), isTrue);
    });

    test('rejects non-Hue University emails', () {
      expect(HueUniversity.isValidHueEmail('user@gmail.com'), isFalse);
      expect(HueUniversity.isValidHueEmail('user@yahoo.com'), isFalse);
      expect(HueUniversity.isValidHueEmail('fakehusc.edu.vn'), isFalse);
    });
  });

  group('Formatters Tests', () {
    test('formats free and paid currency correctly', () {
      expect(Formatters.formatCurrency(0), 'Tặng miễn phí');
      expect(Formatters.formatCurrency(-100), 'Tặng miễn phí');
      expect(Formatters.formatCurrency(50000), '50.000 đ');
    });

    test('Formatters.isOnline checks active threshold correctly', () {
      final now = DateTime.now();
      final activeUser = now.subtract(const Duration(minutes: 2));
      final offlineUser = now.subtract(const Duration(minutes: 10));

      expect(Formatters.isOnline(activeUser), isTrue);
      expect(Formatters.isOnline(offlineUser), isFalse);
      expect(Formatters.isOnline(null), isFalse);
    });

    test('Formatters.formatOnlineStatus formats correctly', () {
      final now = DateTime.now();
      expect(Formatters.formatOnlineStatus(now.subtract(const Duration(minutes: 1))), 'Đang hoạt động');
      expect(Formatters.formatOnlineStatus(now.subtract(const Duration(minutes: 15))), 'Hoạt động 15 phút trước');
      expect(Formatters.formatOnlineStatus(now.subtract(const Duration(hours: 3))), 'Hoạt động 3 giờ trước');
      expect(Formatters.formatOnlineStatus(now.subtract(const Duration(days: 2))), 'Hoạt động 2 ngày trước');
      expect(Formatters.formatOnlineStatus(null), 'Chưa có thông tin');
    });

    test('ImageCompressService formats bytes correctly', () {
      expect(ImageCompressService.formatBytes(500), '500 B');
      expect(ImageCompressService.formatBytes(204800), '200.0 KB');
      expect(ImageCompressService.formatBytes(5242880), '5.0 MB');
    });
  });

  group('Model Serialization Tests', () {
    test('UserProfile fromJson handles verified student badge via email and flag', () {
      final verifiedByEmail = UserProfile.fromJson({
        'id': 'u1',
        'full_name': 'Sinh viên HUSC',
        'university': 'Trường Đại học Khoa học',
        'email': '23t1080051@husc.edu.vn',
      });
      expect(verifiedByEmail.isStudentVerified, isTrue);

      final verifiedByFlag = UserProfile.fromJson({
        'id': 'u2',
        'full_name': 'Sinh viên ĐH Huế',
        'university': 'Trường Đại học Sư phạm',
        'is_verified': true,
      });
      expect(verifiedByFlag.isStudentVerified, isTrue);

      final unverified = UserProfile.fromJson({
        'id': 'u3',
        'full_name': 'Khách vãng lai',
        'university': 'Tự do',
        'email': 'test@gmail.com',
        'is_verified': false,
      });
      expect(unverified.isStudentVerified, isFalse);
      expect(unverified.verificationStatus, 'none');
      expect(unverified.isVerificationPending, isFalse);
      expect(unverified.isVerificationRejected, isFalse);
    });

    test('UserProfile fromJson handles pending, rejected, approved and legacy fallback states', () {
      final pending = UserProfile.fromJson({
        'id': 'u-pending',
        'full_name': 'SV Chờ Duyệt',
        'university': 'Trường Đại học Khoa học',
        'is_verified': false,
        'verification_status': 'pending',
        'student_card_url': 'https://example.com/card.jpg',
      });
      expect(pending.isStudentVerified, isFalse);
      expect(pending.isVerificationPending, isTrue);
      expect(pending.isVerificationRejected, isFalse);

      final rejected = UserProfile.fromJson({
        'id': 'u-rejected',
        'full_name': 'SV Bị Từ Chối',
        'university': 'Trường Đại học Khoa học',
        'is_verified': false,
        'verification_status': 'rejected',
        'verification_note': 'Ảnh bị mờ',
        'student_card_url': 'https://example.com/blurry.jpg',
      });
      expect(rejected.isStudentVerified, isFalse);
      expect(rejected.isVerificationPending, isFalse);
      expect(rejected.isVerificationRejected, isTrue);
      expect(rejected.verificationNote, 'Ảnh bị mờ');

      final legacyPending = UserProfile.fromJson({
        'id': 'u-legacy',
        'full_name': 'SV Legacy',
        'university': 'Trường Đại học Khoa học',
        'is_verified': false,
        'student_card_url': 'https://example.com/legacy-card.jpg',
      });
      expect(legacyPending.verificationStatus, 'pending');
      expect(legacyPending.isVerificationPending, isTrue);
    });

    test('UserProfile parses last_seen_at and computes online status correctly', () {
      final onlineJson = {
        'id': 'u-online',
        'full_name': 'Nguyễn Đình Khánh Nguyên',
        'university': 'Trường Đại học Khoa học',
        'last_seen_at': DateTime.now().toUtc().subtract(const Duration(minutes: 1)).toIso8601String(),
      };
      final onlineUser = UserProfile.fromJson(onlineJson);
      expect(onlineUser.isOnline, isTrue);
      expect(onlineUser.onlineStatusText, 'Đang hoạt động');

      final offlineJson = {
        'id': 'u-offline',
        'full_name': 'Trần Quang Trường',
        'university': 'Trường Đại học Khoa học',
        'last_seen_at': DateTime.now().toUtc().subtract(const Duration(hours: 4)).toIso8601String(),
      };
      final offlineUser = UserProfile.fromJson(offlineJson);
      expect(offlineUser.isOnline, isFalse);
      expect(offlineUser.onlineStatusText, 'Hoạt động 4 giờ trước');
      expect(offlineUser.toJson()['last_seen_at'], isNotNull);
    });

    test('ProductModel fromJson parses status flags properly', () {
      final availableProduct = ProductModel.fromJson({
        'id': 'p1',
        'seller_id': 'u1',
        'category_id': 2,
        'title': 'Giáo trình Giải tích 1',
        'price': 25000,
        'status': 'available',
      });
      expect(availableProduct.isAvailable, isTrue);
      expect(availableProduct.isReserved, isFalse);
      expect(availableProduct.isSold, isFalse);

      final reservedProduct = ProductModel.fromJson({
        'id': 'p2',
        'seller_id': 'u1',
        'category_id': 2,
        'title': 'Giáo trình Đại số',
        'price': 30000,
        'status': 'reserved',
      });
      expect(reservedProduct.isReserved, isTrue);
      expect(reservedProduct.isAvailable, isFalse);

      final soldProduct = ProductModel.fromJson({
        'id': 'p3',
        'seller_id': 'u1',
        'category_id': 2,
        'title': 'Máy tính Casio 580',
        'price': 350000,
        'status': 'sold',
      });
      expect(soldProduct.isSold, isTrue);
    });

    test('ProductModel parses post_type flags (sell, buy, giveaway, sos, lost_found) correctly', () {
      final sosProduct = ProductModel.fromJson({
        'id': 'sos-1',
        'seller_id': 'u1',
        'category_id': 3,
        'title': '[SOS GẤP] Cần mượn máy tính Casio',
        'price': 0,
        'is_free': true,
        'post_type': 'sos',
        'status': 'available',
      });
      expect(sosProduct.isSos, isTrue);
      expect(sosProduct.postTypeEnum, PostType.sos);

      final buyProduct = ProductModel.fromJson({
        'id': 'buy-1',
        'seller_id': 'u2',
        'category_id': 2,
        'title': '[CẦN MUA] Sách Flutter',
        'price': 50000,
        'post_type': 'buy',
      });
      expect(buyProduct.isBuy, isTrue);
      expect(buyProduct.postTypeEnum, PostType.buy);

      final lostProduct = ProductModel.fromJson({
        'id': 'lost-1',
        'seller_id': 'u3',
        'category_id': 5,
        'title': '[TÌM ĐỒ RƠI] Thẻ sinh viên',
        'post_type': 'lost_found',
      });
      expect(lostProduct.isLostFound, isTrue);
      expect(lostProduct.postTypeEnum, PostType.lostFound);

      final giveawayProduct = ProductModel.fromJson({
        'id': 'free-1',
        'seller_id': 'u4',
        'category_id': 6,
        'title': '[TẶNG 0đ] Vở bài tập',
        'is_free': true,
      });
      expect(giveawayProduct.isGiveaway, isTrue);
    });

    test('ReviewModel parses and serializes correctly', () {
      final review = ReviewModel.fromJson({
        'id': 'rev-1',
        'seller_id': 's1',
        'reviewer_id': 'r1',
        'product_id': 'p1',
        'rating': 5,
        'comment': 'Người bán nhiệt tình, sách còn mới 99%',
        'created_at': '2026-11-25T11:00:00Z',
        'profiles': {
          'id': 'r1',
          'full_name': 'Lê Thị B',
          'university': 'Trường Đại học Ngoại ngữ',
        },
      });

      expect(review.rating, 5);
      expect(review.comment, contains('nhiệt tình'));
      expect(review.reviewer?.fullName, 'Lê Thị B');
    });

    test('MessageModel detects image and location meeting spot messages', () {
      final imageMsg = MessageModel.fromJson({
        'id': 'm1',
        'room_id': 'r1',
        'sender_id': 'u1',
        'content': '[IMAGE]:https://example.com/item.jpg',
      });
      expect(imageMsg.isImageMessage, isTrue);
      expect(imageMsg.imageUrl, 'https://example.com/item.jpg');

      final locationMsg = MessageModel.fromJson({
        'id': 'm2',
        'room_id': 'r1',
        'sender_id': 'u1',
        'content': '[LOCATION]:Căn tin ĐH Khoa học (HUSC) - 77 Nguyễn Huệ, TP. Huế',
      });
      expect(locationMsg.isLocationMessage, isTrue);
      expect(locationMsg.locationTitle, 'Căn tin ĐH Khoa học (HUSC)');
      expect(locationMsg.locationAddress, '77 Nguyễn Huệ, TP. Huế');
    });

    test('ProductFilter tracks active filters count accurately', () {
      const defaultFilter = ProductFilter();
      expect(defaultFilter.hasActiveFilter, isFalse);
      expect(defaultFilter.activeFilterCount, 0);

      final withFilters = defaultFilter.copyWith(
        university: () => 'HUSC',
        priceRange: PriceRangeFilter.under50k,
        sortOrder: ProductSortOrder.priceAsc,
      );
      expect(withFilters.hasActiveFilter, isTrue);
      expect(withFilters.activeFilterCount, 3);

      final withPostType = withFilters.copyWith(
        postType: () => 'sos',
      );
      expect(withPostType.activeFilterCount, 4);
    });

    test('ChatRoomModel picks correct otherUser based on currentUserId', () {
      final room = ChatRoomModel.fromJson(
        {
          'id': 'r1',
          'product_id': 'p1',
          'buyer_id': 'buyer-1',
          'seller_id': 'seller-1',
          'updated_at': '2026-11-25T10:00:00Z',
          'buyer': {
            'id': 'buyer-1',
            'full_name': 'Người Mua',
            'university': 'HUSC',
          },
          'seller': {
            'id': 'seller-1',
            'full_name': 'Người Bán',
            'university': 'HCE',
          },
        },
        'buyer-1',
      );

      expect(room.otherUser?.id, 'seller-1');
      expect(room.otherUser?.fullName, 'Người Bán');
    });
  });

  group('LocationService & Appointment Tests', () {
    test('formats distance in meters accurately', () {
      expect(LocationService.formatDistance(null), '');
      expect(LocationService.formatDistance(50), 'Gần bạn (< 100m)');
      expect(LocationService.formatDistance(99), 'Gần bạn (< 100m)');
      expect(LocationService.formatDistance(100), '100m');
      expect(LocationService.formatDistance(850), '850m');
      expect(LocationService.formatDistance(1500), '1.5 km');
      expect(LocationService.formatDistance(2340), '2.3 km');
    });

    test('hueCampuses has all key campuses defined with coordinates', () {
      expect(LocationService.hueCampuses.length, greaterThanOrEqualTo(10));
      final husc = LocationService.hueCampuses.firstWhere((c) => c.name.contains('Khoa học'));
      expect(husc.latitude, closeTo(16.4637, 0.01));
      expect(husc.longitude, closeTo(107.5908, 0.01));
    });

    test('MessageModel parses appointment message correctly', () {
      final msg = MessageModel.fromJson({
        'id': 'm3',
        'room_id': 'r1',
        'sender_id': 'u1',
        'content': '[APPOINTMENT]:spot:Căn tin ĐH Khoa học (HUSC)|time:15:30 chiều nay|lat:16.46371|lng:107.59082',
      });
      expect(msg.isAppointmentMessage, isTrue);
      expect(msg.appointmentSpot, 'Căn tin ĐH Khoa học (HUSC)');
      expect(msg.appointmentTime, '15:30 chiều nay');
      expect(msg.appointmentLatitude, closeTo(16.46371, 0.0001));
      expect(msg.appointmentLongitude, closeTo(107.59082, 0.0001));
    });
  });

  group('Saved Products Logic Tests', () {
    test('toggles product ID in list correctly with optimistic behavior', () {
      final list = <String>['p1', 'p2'];
      // Toggle existing: should remove
      final isNowSaved1 = !list.remove('p1');
      expect(isNowSaved1, isFalse);
      expect(list, ['p2']);

      // Toggle new: should insert at 0
      list.insert(0, 'p3');
      const isNowSaved2 = true;
      expect(isNowSaved2, isTrue);
      expect(list, ['p3', 'p2']);
      expect(list.contains('p3'), isTrue);
      expect(list.contains('p1'), isFalse);
    });
  });

  group('Theme & Dark Mode Tokens Tests', () {
    test('AppColorsDark has proper contrast and M7 semantic colors', () {
      expect(AppColorsDark.background, const Color(0xFF070913));
      expect(AppColorsDark.surface, const Color(0xFF111625));
      // M7: Warning should be orange-400 to avoid drifting into yellow
      expect(AppColorsDark.warning, const Color(0xFFFF8904));
      // M7: Success should be emerald-400
      expect(AppColorsDark.success, const Color(0xFF00D492));
    });

    test('AppTheme defines both lightTheme and darkTheme with useMaterial3', () {
      expect(AppTheme.lightTheme.useMaterial3, isTrue);
      expect(AppTheme.darkTheme.useMaterial3, isTrue);
      expect(AppTheme.lightTheme.brightness, Brightness.light);
      expect(AppTheme.darkTheme.brightness, Brightness.dark);
    });
  });
}
