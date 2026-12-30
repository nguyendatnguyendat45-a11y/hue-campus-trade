import 'package:flutter/material.dart';

/// Design tokens theo phong cách CameraHub / Canon Editorial (đỏ đậm, nền trắng sạch, thẻ xám nhạt)
class AppColors {
  // Brand Primary - Đỏ Canon sang trọng
  static const Color primary = Color(0xFFCC0000);
  static const Color primaryDark = Color(0xFFA30000);
  static const Color primaryLight = Color(0xFFFECACA);
  static const Color primaryTint = Color(0xFFFEF2F2);

  // Neutrals / Surfaces (trắng tinh khiết + nền xám lạnh #F3F4F6 giống Canon)
  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Colors.white;
  static const Color cardColor = Colors.white;
  static const Color border = Color(0xFFE5E7EB);
  static const Color borderSubtle = Color(0xFFF3F4F6);
  static const Color searchFill = Color(0xFFF3F4F6);

  // Typography
  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF4B5563);
  static const Color textMuted = Color(0xFF9CA3AF);

  // Điểm nhấn riêng của CameraHub
  static const Color price = Color(0xFFCC0000); // Giá bán đỏ Canon nổi bật
  static const Color flashStart = Color(0xFFCC0000); // Gradient đỏ hero
  static const Color flashEnd = Color(0xFF5A0000);
  static const Color trust = Color(0xFF111827); // Dải giới thiệu tối giản
  static const Color trustBg = Color(0xFFF3F4F6);

  // Semantic Status (Theo chuẩn N4 & M7)
  static const Color success = Color(0xFF059669); // Emerald-600
  static const Color successBg = Color(0xFFECFDF5); // Emerald-50

  static const Color warning = Color(0xFFD97706); // Amber-600
  static const Color warningBg = Color(0xFFFFFBEB); // Amber-50

  static const Color error = Color(0xFFDC2626); // Red-600
  static const Color errorBg = Color(0xFFFEF2F2); // Red-50

  static const Color secondary = Color(0xFFD97706);

  // ==============================================================================
  // THEME CONTEXT HELPERS (TỰ ĐỘNG LẤY MÀU PHÙ HỢP VỚI LIGHT / DARK THEME)
  // ==============================================================================
  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color surfaceOf(BuildContext context) =>
      isDark(context) ? AppColorsDark.surface : surface;

  static Color backgroundOf(BuildContext context) =>
      isDark(context) ? AppColorsDark.background : background;

  static Color cardColorOf(BuildContext context) =>
      isDark(context) ? AppColorsDark.cardColor : cardColor;

  static Color surfaceOverlayOf(BuildContext context) =>
      isDark(context) ? AppColorsDark.surfaceOverlay : surface;

  static Color borderOf(BuildContext context) =>
      isDark(context) ? AppColorsDark.border : border;

  static Color borderSubtleOf(BuildContext context) =>
      isDark(context) ? AppColorsDark.borderSubtle : borderSubtle;

  static Color borderStrongOf(BuildContext context) =>
      isDark(context) ? AppColorsDark.borderStrong : border;

  static Color textPrimaryOf(BuildContext context) =>
      isDark(context) ? AppColorsDark.textPrimary : textPrimary;

  static Color textSecondaryOf(BuildContext context) =>
      isDark(context) ? AppColorsDark.textSecondary : textSecondary;

  static Color textMutedOf(BuildContext context) =>
      isDark(context) ? AppColorsDark.textMuted : textMuted;

  static Color searchFillOf(BuildContext context) =>
      isDark(context) ? AppColorsDark.searchFill : searchFill;

  static Color priceOf(BuildContext context) =>
      isDark(context) ? AppColorsDark.price : price;

  static Color trustOf(BuildContext context) =>
      isDark(context) ? AppColorsDark.trust : trust;

  static Color trustBgOf(BuildContext context) =>
      isDark(context) ? AppColorsDark.trustBg : trustBg;

  static Color primaryOf(BuildContext context) =>
      isDark(context) ? AppColorsDark.primary : primary;

  static Color primaryDarkOf(BuildContext context) =>
      isDark(context) ? AppColorsDark.primaryDark : primaryDark;

  static Color primaryLightOf(BuildContext context) =>
      isDark(context) ? AppColorsDark.primaryLight : primaryLight;

  static Color primaryTintOf(BuildContext context) =>
      isDark(context) ? AppColorsDark.primaryTint : primaryTint;

  static Color successOf(BuildContext context) =>
      isDark(context) ? AppColorsDark.success : success;

  static Color successBgOf(BuildContext context) =>
      isDark(context) ? AppColorsDark.successBg : successBg;

  static Color warningOf(BuildContext context) =>
      isDark(context) ? AppColorsDark.warning : warning;

  static Color warningBgOf(BuildContext context) =>
      isDark(context) ? AppColorsDark.warningBg : warningBg;

  static Color errorOf(BuildContext context) =>
      isDark(context) ? AppColorsDark.error : error;

  static Color errorBgOf(BuildContext context) =>
      isDark(context) ? AppColorsDark.errorBg : errorBg;
}

/// Dark Mode Tokens theo phong cách Studio Đen tối giản (CameraHub Dark)
class AppColorsDark {
  // Brand Primary (đỏ sáng, độ tương phản cao trên nền studio đen)
  static const Color primary = Color(0xFFEF4444);
  static const Color primaryDark = Color(0xFFFCA5A5);
  static const Color primaryLight = Color(0x33EF4444); // 20%
  static const Color primaryTint = Color(0x26EF4444); // 15%

  // Neutrals / Surfaces (đen studio -> than chì -> lớp nổi)
  static const Color background = Color(0xFF0B0B0E);
  static const Color surface = Color(0xFF141418);
  static const Color surfaceOverlay = Color(0xFF1E1E24);
  static const Color cardColor = Color(0xFF141418);
  static const Color border = Color(0x26FFFFFF);
  static const Color borderSubtle = Color(0x14FFFFFF);
  static const Color borderStrong = Color(0x40FFFFFF);
  static const Color searchFill = Color(0xFF1F1F26);

  // Typography
  static const Color textPrimary = Color(0xFFF9FAFB);
  static const Color textSecondary = Color(0xFFD1D5DB);
  static const Color textMuted = Color(0xFF9CA3AF);

  // Điểm nhấn riêng của CameraHub
  static const Color price = Color(0xFFFF6B6B);
  static const Color trust = Color(0xFFF3F4F6);
  static const Color trustBg = Color(0xFF141418);

  // Semantic Status (M7 & tokens.css)
  static const Color success = Color(0xFF00D492); // M7: Emerald-400
  static const Color successBg = Color(0x2600BC7D); // rgba(0, 188, 125, 0.15)

  static const Color warning = Color(
    0xFFFF8904,
  ); // M7: Orange-400 (không trôi sang vàng)
  static const Color warningBg = Color(0x26FE9A00); // rgba(254, 154, 0, 0.15)

  static const Color error = Color(0xFFFF6467); // M7: Red-400
  static const Color errorBg = Color(0x26FB2C36); // rgba(251, 44, 54, 0.15)

  static const Color secondary = Color(0xFFFF8904);
}
