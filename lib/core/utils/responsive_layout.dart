import 'package:flutter/material.dart';

/// Các ngưỡng kích thước màn hình theo chuẩn hiện đại
class ResponsiveBreakpoints {
  const ResponsiveBreakpoints._();

  static const double mobileMax = 650;
  static const double tabletMax = 950;
  static const double desktopMax = 1250;
}

/// Lớp kiểm tra thiết bị & breakpoint
class Responsive {
  const Responsive._();

  /// Điện thoại màn hình dọc (< 800px)
  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 800;

  /// Màn hình rộng: iPad ngang, Tablet ngang, Laptop & Trình duyệt Web (>= 800px)
  static bool isWide(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= 800;

  /// Màn hình Tablet (650px - 950px)
  static bool isTablet(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return width >= 650 && width < 950;
  }

  /// Màn hình Desktop/Web lớn (>= 1200px)
  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= 1200;

  /// Tính số cột cho lưới sản phẩm linh hoạt theo bề rộng thực tế
  static int getProductColumns(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < 600) return 2; // Điện thoại: 2 cột
    if (width < 900) return 3; // iPad/Tablet: 3 cột
    if (width < 1300) return 4; // iPad ngang / Laptop nhỏ: 4 cột
    return 5; // Màn hình Web lớn / Desktop: 5 cột
  }
}

/// Widget căn giữa và giới hạn bề rộng nội dung trên Web / iPad ngang để tránh bị dãn vô hạn
class ResponsiveCenterBox extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  const ResponsiveCenterBox({
    super.key,
    required this.child,
    this.maxWidth = 1200,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    Widget content = Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: SizedBox(
          width: double.infinity,
          child: child,
        ),
      ),
    );

    if (padding != null) {
      content = Padding(padding: padding!, child: content);
    }

    return content;
  }
}
