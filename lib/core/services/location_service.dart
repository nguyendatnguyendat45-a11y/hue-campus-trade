import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

/// Mô hình một cơ sở / ký túc xá thuộc Đại học Huế
class HueCampusLocation {
  final String id;
  final String name;
  final String shortName;
  final String address;
  final double latitude;
  final double longitude;
  final String zone;

  const HueCampusLocation({
    required this.id,
    required this.name,
    required this.shortName,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.zone,
  });
}

/// Dịch vụ xử lý định vị, tính khoảng cách và tương tác Google Maps
class LocationService {
  /// Danh sách tọa độ GPS chuẩn xác của 12 cơ sở & KTX Đại học Huế
  static const List<HueCampusLocation> hueCampuses = [
    // 1. Cụm Bờ Nam - Trung tâm (Lê Lợi / Nguyễn Huệ / Ngô Quyền)
    HueCampusLocation(
      id: 'husc',
      name: 'Trường Đại học Khoa học (HUSC)',
      shortName: 'ĐH Khoa học',
      address: '77 Nguyễn Huệ, P. Phú Nhuận, TP. Huế',
      latitude: 16.4589,
      longitude: 107.5936,
      zone: 'Cụm Trung tâm (Nguyễn Huệ / Lê Lợi)',
    ),
    HueCampusLocation(
      id: 'dhsp',
      name: 'Trường Đại học Sư phạm (DHSP)',
      shortName: 'ĐH Sư phạm',
      address: '34 Lê Lợi, P. Phú Nhuận, TP. Huế',
      latitude: 16.4678,
      longitude: 107.5879,
      zone: 'Cụm Trung tâm (Nguyễn Huệ / Lê Lợi)',
    ),
    HueCampusLocation(
      id: 'hueump',
      name: 'Trường Đại học Y - Dược (HueUMP)',
      shortName: 'ĐH Y Dược',
      address: '06 Ngô Quyền, P. Vĩnh Ninh, TP. Huế',
      latitude: 16.4633,
      longitude: 107.5842,
      zone: 'Cụm Trung tâm (Nguyễn Huệ / Lê Lợi)',
    ),
    HueCampusLocation(
      id: 'ktx_dong_da',
      name: 'Ký túc xá Đống Đa ĐH Huế',
      shortName: 'KTX Đống Đa',
      address: '01 Đống Đa, P. Phú Nhuận, TP. Huế',
      latitude: 16.4578,
      longitude: 107.5921,
      zone: 'Cụm Trung tâm (Nguyễn Huệ / Lê Lợi)',
    ),
    HueCampusLocation(
      id: 'hua',
      name: 'Trường Đại học Nghệ thuật (HUA)',
      shortName: 'ĐH Nghệ thuật',
      address: '10 Phan Chu Trinh, TP. Huế',
      latitude: 16.4608,
      longitude: 107.5899,
      zone: 'Cụm Trung tâm (Nguyễn Huệ / Lê Lợi)',
    ),

    // 2. Cụm Trường Bia - An Cựu / An Tây
    HueCampusLocation(
      id: 'hce',
      name: 'Trường Đại học Kinh tế (HCE)',
      shortName: 'ĐH Kinh tế',
      address: '99 Hồ Đắc Di, P. An Cựu, TP. Huế',
      latitude: 16.4452,
      longitude: 107.5985,
      zone: 'Cụm Trường Bia - An Cựu',
    ),
    HueCampusLocation(
      id: 'huflis',
      name: 'Trường Đại học Ngoại ngữ (HUFLIS)',
      shortName: 'ĐH Ngoại ngữ',
      address: '57 Nguyễn Khoa Chiêm, P. An Cựu, TP. Huế',
      latitude: 16.4428,
      longitude: 107.5960,
      zone: 'Cụm Trường Bia - An Cựu',
    ),
    HueCampusLocation(
      id: 'hul',
      name: 'Trường Đại học Luật (HUL)',
      shortName: 'ĐH Luật',
      address: 'Đường Võ Văn Kiệt, P. An Tây, TP. Huế',
      latitude: 16.4385,
      longitude: 107.5912,
      zone: 'Cụm Trường Bia - An Cựu',
    ),
    HueCampusLocation(
      id: 'ktx_truong_bia',
      name: 'Ký túc xá Trường Bia ĐH Huế',
      shortName: 'KTX Trường Bia',
      address: 'Khu quy hoạch Trường Bia, TP. Huế',
      latitude: 16.4440,
      longitude: 107.5970,
      zone: 'Cụm Trường Bia - An Cựu',
    ),
    HueCampusLocation(
      id: 'hue_gdtc',
      name: 'Khoa Giáo dục Thể chất ĐH Huế',
      shortName: 'Khoa GDTC',
      address: 'Đường Nguyễn Khánh Toàn, TP. Huế',
      latitude: 16.4468,
      longitude: 107.6015,
      zone: 'Cụm Trường Bia - An Cựu',
    ),

    // 3. Cụm Bờ Bắc - Thành Nội
    HueCampusLocation(
      id: 'huaf',
      name: 'Trường Đại học Nông Lâm (HUAF)',
      shortName: 'ĐH Nông Lâm',
      address: '102 Phùng Hưng, P. Thuận Thành, TP. Huế',
      latitude: 16.4789,
      longitude: 107.5755,
      zone: 'Cụm Bờ Bắc (Thành Nội)',
    ),
    HueCampusLocation(
      id: 'ktx_tay_loc',
      name: 'Ký túc xá Tây Lộc (Thành Nội)',
      shortName: 'KTX Tây Lộc',
      address: 'Phường Tây Lộc, TP. Huế',
      latitude: 16.4815,
      longitude: 107.5710,
      zone: 'Cụm Bờ Bắc (Thành Nội)',
    ),
  ];

  /// Yêu cầu cấp quyền vị trí và lấy tọa độ hiện tại
  static Future<Position?> getCurrentLocation({
    bool requestIfNotGranted = true,
  }) async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        debugPrint('Dịch vụ định vị GPS chưa được bật');
        return null;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied && requestIfNotGranted) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }

      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 10),
        ),
      );
    } catch (e) {
      debugPrint('Lỗi lấy vị trí: $e');
      return null;
    }
  }

  /// Tính khoảng cách (mét) giữa 2 tọa độ GPS
  static double? calculateDistance({
    required double? lat1,
    required double? lon1,
    required double? lat2,
    required double? lon2,
  }) {
    if (lat1 == null || lon1 == null || lat2 == null || lon2 == null) {
      return null;
    }
    try {
      return Geolocator.distanceBetween(lat1, lon1, lat2, lon2);
    } catch (_) {
      return null;
    }
  }

  /// Định dạng khoảng cách sang chuỗi tiếng Việt dễ hiểu
  static String formatDistance(double? meters) {
    if (meters == null) return '';
    if (meters < 100) {
      return 'Gần bạn (< 100m)';
    }
    if (meters < 1000) {
      return '${meters.toInt()}m';
    }
    return '${(meters / 1000).toStringAsFixed(1)} km';
  }

  /// Mở ứng dụng Google Maps để chỉ đường hoặc xem vị trí
  static Future<bool> openGoogleMaps({
    double? latitude,
    double? longitude,
    String? locationName,
  }) async {
    Uri uri;

    if (latitude != null && longitude != null) {
      // Mở Google Maps điều hướng trực tiếp đến tọa độ
      uri = Uri.parse(
        'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude',
      );
    } else if (locationName != null && locationName.trim().isNotEmpty) {
      // Tìm kiếm theo tên địa điểm kèm TP. Huế
      final query = locationName.toLowerCase().contains('huế')
          ? locationName
          : '$locationName, TP. Huế';
      uri = Uri.parse(
        'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(query)}',
      );
    } else {
      return false;
    }

    try {
      if (await canLaunchUrl(uri)) {
        return await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        return await launchUrl(uri, mode: LaunchMode.platformDefault);
      }
    } catch (e) {
      debugPrint('Không thể mở Google Maps: $e');
      return false;
    }
  }
}

/// Notifier quản lý vị trí GPS hiện tại của người dùng
class UserLocationNotifier extends Notifier<Position?> {
  @override
  Position? build() => null;

  Future<Position?> refreshLocation({bool requestIfNotGranted = true}) async {
    final pos = await LocationService.getCurrentLocation(
      requestIfNotGranted: requestIfNotGranted,
    );
    if (pos != null) {
      state = pos;
    }
    return pos;
  }

  void setLocation(Position pos) {
    state = pos;
  }

  void clear() {
    state = null;
  }
}

final userLocationProvider = NotifierProvider<UserLocationNotifier, Position?>(
  UserLocationNotifier.new,
);
