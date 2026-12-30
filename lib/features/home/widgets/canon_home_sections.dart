import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../product/models/category.dart';

/// Cho phép vùng cuộn ngang dùng được cả con lăn chuột, kéo chuột và thanh cuộn trực quan.
class _HorizontalWheelScroller extends StatefulWidget {
  final Widget Function(BuildContext context, ScrollController controller)
      builder;
  final EdgeInsetsGeometry scrollbarPadding;

  const _HorizontalWheelScroller({
    required this.builder,
    this.scrollbarPadding = EdgeInsets.zero,
  });

  @override
  State<_HorizontalWheelScroller> createState() =>
      _HorizontalWheelScrollerState();
}

class _HorizontalWheelScrollerState extends State<_HorizontalWheelScroller> {
  final ScrollController _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handlePointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent || !_controller.hasClients) return;

    final position = _controller.position;
    if (position.maxScrollExtent <= position.minScrollExtent) return;

    final rawDelta = event.scrollDelta.dx.abs() > event.scrollDelta.dy.abs()
        ? event.scrollDelta.dx
        : event.scrollDelta.dy;
    if (rawDelta == 0) return;

    final target = (position.pixels + rawDelta).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    // Nếu đã chạm biên theo hướng cuộn, nhường lại sự kiện cho trang cuộn dọc.
    if ((target - position.pixels).abs() < 0.5) return;

    GestureBinding.instance.pointerSignalResolver.register(event, (_) {
      if (!_controller.hasClients) return;
      _controller.jumpTo(target);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final trackColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.06);
    final thumbIdleColor = isDark
        ? Colors.white.withValues(alpha: 0.32)
        : Colors.black.withValues(alpha: 0.28);

    return Listener(
      onPointerSignal: _handlePointerSignal,
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(
          scrollbars: false,
          dragDevices: {
            PointerDeviceKind.touch,
            PointerDeviceKind.mouse,
            PointerDeviceKind.trackpad,
            PointerDeviceKind.stylus,
          },
        ),
        child: RawScrollbar(
          controller: _controller,
          thumbVisibility: true,
          trackVisibility: true,
          interactive: true,
          thickness: 4.5,
          radius: const Radius.circular(999),
          minThumbLength: 36,
          padding: widget.scrollbarPadding,
          trackColor: trackColor,
          trackRadius: const Radius.circular(999),
          thumbColor: thumbIdleColor,
          child: widget.builder(context, _controller),
        ),
      ),
    );
  }
}

/// Banner chính phong cách Canon Việt Nam:
/// Nền đỏ thẫm sunburst, chữ trắng đậm bên trái, pill tags, chấm tròn dọc bên phải.
class CanonHeroCarousel extends StatefulWidget {
  final VoidCallback? onPostTap;
  final ValueChanged<String>? onSearchTag;
  final VoidCallback? onExploreTap;

  const CanonHeroCarousel({
    super.key,
    this.onPostTap,
    this.onSearchTag,
    this.onExploreTap,
  });

  @override
  State<CanonHeroCarousel> createState() => _CanonHeroCarouselState();
}

class _CanonHeroCarouselState extends State<CanonHeroCarousel> {
  final PageController _pageController = PageController();
  int _activeSlide = 0;
  Timer? _autoTimer;

  static const int _slideCount = 3;

  @override
  void initState() {
    super.initState();
    _autoTimer = Timer.periodic(const Duration(seconds: 6), (_) {
      if (!mounted || !_pageController.hasClients) return;
      final next = (_activeSlide + 1) % _slideCount;
      _pageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 520),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.sizeOf(context).width;
    final isWide = screenW >= 800;
    final bannerHeight = isWide ? 400.0 : 250.0;

    return SizedBox(
      width: double.infinity,
      height: bannerHeight,
      child: Stack(
        children: [
          PageView(
            controller: _pageController,
            onPageChanged: (index) => setState(() => _activeSlide = index),
            children: [
              _buildPrimeLensSlide(context, isWide),
              _buildStudioSlide(context, isWide),
              _buildCommunitySlide(context, isWide),
            ],
          ),
          // Dải chấm chuyển slide dọc bên phải (giống hệt Canon Việt Nam)
          Positioned(
            right: isWide ? 24 : 12,
            top: 0,
            bottom: 0,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(_slideCount, (index) {
                  final active = index == _activeSlide;
                  return GestureDetector(
                    onTap: () {
                      _pageController.animateToPage(
                        index,
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeOutCubic,
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        width: active ? 20 : 8,
                        height: active ? 20 : 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: active
                              ? Colors.transparent
                              : Colors.white.withValues(alpha: 0.45),
                          border: active
                              ? Border.all(
                                  color: const Color(0xFFFF3B30),
                                  width: 2,
                                )
                              : null,
                        ),
                        child: active
                            ? Center(
                                child: Container(
                                  width: 6,
                                  height: 6,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFFF3B30),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              )
                            : null,
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrimeLensSlide(BuildContext context, bool isWide) {
    final horizontalPad = isWide ? 64.0 : 20.0;
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/images/hero_prime_lenses.jpg',
          fit: BoxFit.cover,
          alignment: Alignment.centerRight,
        ),
        // Lớp gradient mờ bên trái đảm bảo chữ trắng luôn cực sắc nét trên mọi màn hình
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                const Color(0xFF2B0000).withValues(alpha: 0.90),
                const Color(0xFF5A0000).withValues(alpha: 0.58),
                Colors.transparent,
              ],
              stops: const [0.0, 0.48, 0.85],
            ),
          ),
        ),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1280),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                horizontalPad,
                16,
                isWide ? 64 : 40,
                16,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: isWide ? 560 : 270,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'BỘ 3',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isWide ? 60 : 32,
                          fontWeight: FontWeight.w900,
                          height: 0.95,
                          letterSpacing: 1.5,
                          shadows: const [
                            Shadow(
                              color: Color(0x80000000),
                              blurRadius: 16,
                              offset: Offset(0, 6),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'ỐNG KÍNH PRIME',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isWide ? 40 : 21,
                          fontWeight: FontWeight.w900,
                          height: 1.05,
                          letterSpacing: -0.5,
                          shadows: const [
                            Shadow(
                              color: Color(0x80000000),
                              blurRadius: 14,
                              offset: Offset(0, 5),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: isWide ? 14 : 8),
                      Text(
                        'TIỆN DỤNG\nDÀNH CHO MÁY ẢNH & NHIẾP ẢNH GIA',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.92),
                          fontSize: isWide ? 15 : 10.5,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                          height: 1.35,
                        ),
                      ),
                      SizedBox(height: isWide ? 22 : 12),
                      Wrap(
                        spacing: isWide ? 10 : 6,
                        runSpacing: isWide ? 8 : 6,
                        children: [
                          _heroPillTag(
                            label: '50mm f/1.8 STM',
                            isWide: isWide,
                            onTap: () => widget.onSearchTag?.call('50mm'),
                          ),
                          _heroPillTag(
                            label: '35mm f/1.8 IS',
                            isWide: isWide,
                            onTap: () => widget.onSearchTag?.call('35mm'),
                          ),
                          if (isWide)
                            _heroPillTag(
                              label: '85mm f/2 Macro',
                              isWide: isWide,
                              onTap: () => widget.onSearchTag?.call('85mm'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStudioSlide(BuildContext context, bool isWide) {
    final horizontalPad = isWide ? 64.0 : 20.0;
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/images/camerahub_welcome.jpg',
          fit: BoxFit.cover,
        ),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                const Color(0xFF0A0A0D).withValues(alpha: 0.92),
                const Color(0xFF280606).withValues(alpha: 0.72),
                const Color(0xFF0A0A0D).withValues(alpha: 0.30),
              ],
            ),
          ),
        ),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1280),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                horizontalPad,
                16,
                isWide ? 64 : 40,
                16,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: isWide ? 540 : 270),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'CAMERAHUB MARKETPLACE',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isWide ? 11.5 : 9.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                      SizedBox(height: isWide ? 14 : 8),
                      Text(
                        'Nâng cấp thiết bị\nnhiếp ảnh của bạn',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isWide ? 44 : 23,
                          fontWeight: FontWeight.w800,
                          height: 1.1,
                          letterSpacing: -0.5,
                        ),
                      ),
                      SizedBox(height: isWide ? 12 : 8),
                      Text(
                        'Mua bán máy ảnh, ống kính & phụ kiện đã qua sử dụng nhanh chóng, gặp mặt kiểm tra tận tay.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.88),
                          fontSize: isWide ? 15 : 11.5,
                          height: 1.4,
                        ),
                      ),
                      SizedBox(height: isWide ? 22 : 12),
                      FilledButton(
                        onPressed: widget.onPostTap,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          minimumSize: Size(0, isWide ? 44 : 36),
                          padding: EdgeInsets.symmetric(
                            horizontal: isWide ? 24 : 16,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        child: Text(
                          'Đăng tin ngay',
                          style: TextStyle(
                            fontSize: isWide ? 14 : 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCommunitySlide(BuildContext context, bool isWide) {
    final horizontalPad = isWide ? 64.0 : 20.0;
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/images/bento_lens.jpg',
          fit: BoxFit.cover,
          alignment: Alignment.centerRight,
        ),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                const Color(0xFF4A0000).withValues(alpha: 0.94),
                const Color(0xFF990000).withValues(alpha: 0.68),
                const Color(0xFF1A0000).withValues(alpha: 0.35),
              ],
            ),
          ),
        ),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1280),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                horizontalPad,
                16,
                isWide ? 64 : 40,
                16,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: isWide ? 540 : 270),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Săn deal ống kính\n& thiết bị cũ',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isWide ? 44 : 23,
                          fontWeight: FontWeight.w800,
                          height: 1.1,
                          letterSpacing: -0.5,
                        ),
                      ),
                      SizedBox(height: isWide ? 12 : 8),
                      Text(
                        'Hàng trăm lựa chọn máy ảnh mirrorless, DSLR, ống kính và phụ kiện giá sinh viên.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: isWide ? 15 : 11.5,
                          height: 1.4,
                        ),
                      ),
                      SizedBox(height: isWide ? 22 : 12),
                      OutlinedButton(
                        onPressed: widget.onExploreTap,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(
                            color: Colors.white,
                            width: 1.2,
                          ),
                          minimumSize: Size(0, isWide ? 44 : 36),
                          padding: EdgeInsets.symmetric(
                            horizontal: isWide ? 24 : 16,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        child: Text(
                          'Khám phá ngay',
                          style: TextStyle(
                            fontSize: isWide ? 14 : 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _heroPillTag({
    required String label,
    required bool isWide,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isWide ? 16 : 10,
          vertical: isWide ? 8 : 5,
        ),
        decoration: BoxDecoration(
          color: const Color(0x66000000),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.65),
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: Colors.white,
            fontSize: isWide ? 12.5 : 10,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// 3 thẻ đối tượng người dùng bo góc tối màu (giống ảnh chụp màn hình 2 của Canon)
class CanonAudienceCards extends StatelessWidget {
  final VoidCallback? onBeginnerTap;
  final VoidCallback? onProTap;
  final VoidCallback? onStudioTap;

  const CanonAudienceCards({
    super.key,
    this.onBeginnerTap,
    this.onProTap,
    this.onStudioTap,
  });

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 760;

    final cards = [
      _AudienceCardData(
        title: 'Dành cho người mới',
        imageAsset: 'assets/images/bento_compact.jpg',
        onTap: onBeginnerTap,
      ),
      _AudienceCardData(
        title: 'Dành cho chuyên gia hình ảnh',
        imageAsset: 'assets/images/bento_mirrorless.jpg',
        onTap: onProTap,
      ),
      _AudienceCardData(
        title: 'Dành cho studio & doanh nghiệp',
        imageAsset: 'assets/images/bento_lens.jpg',
        onTap: onStudioTap,
      ),
    ];

    if (isWide) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
        child: Row(
          children: [
            for (var i = 0; i < cards.length; i++) ...[
              if (i > 0) const SizedBox(width: 18),
              Expanded(
                child: SizedBox(
                  height: 220,
                  child: _buildCard(cards[i], isWide: true),
                ),
              ),
            ],
          ],
        ),
      );
    }

    return SizedBox(
      height: 188,
      child: _HorizontalWheelScroller(
        scrollbarPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 2,
        ),
        builder: (context, controller) => ListView.separated(
          controller: controller,
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
          itemCount: cards.length,
          separatorBuilder: (_, _) => const SizedBox(width: 12),
          itemBuilder: (context, index) => SizedBox(
            width: 248,
            child: _buildCard(cards[index], isWide: false),
          ),
        ),
      ),
    );
  }

  Widget _buildCard(_AudienceCardData data, {required bool isWide}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Material(
        color: const Color(0xFF111114),
        child: InkWell(
          onTap: data.onTap,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(data.imageAsset, fit: BoxFit.cover),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.30),
                      Colors.black.withValues(alpha: 0.62),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      data.title,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isWide ? 20 : 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                        shadows: const [
                          Shadow(
                            color: Color(0x88000000),
                            blurRadius: 10,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: isWide ? 18 : 12),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isWide ? 22 : 16,
                        vertical: isWide ? 10 : 7,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.85),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        'Tìm hiểu thêm',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isWide ? 13.5 : 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AudienceCardData {
  final String title;
  final String imageAsset;
  final VoidCallback? onTap;

  const _AudienceCardData({
    required this.title,
    required this.imageAsset,
    this.onTap,
  });
}

/// Thanh tab danh mục nền xám nhạt với icon phía trên chữ (giống ảnh chụp màn hình 3 của Canon)
class CanonCategoryTabStrip extends StatelessWidget {
  final List<CategoryModel> categories;
  final int? selectedCategoryId;
  final ValueChanged<int?> onSelect;
  final IconData Function(CategoryModel) iconBuilder;

  const CanonCategoryTabStrip({
    super.key,
    required this.categories,
    required this.selectedCategoryId,
    required this.onSelect,
    required this.iconBuilder,
  });

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) return const SizedBox.shrink();
    final isDark = AppColors.isDark(context);
    final stripBg = isDark ? const Color(0xFF141418) : const Color(0xFFF3F4F6);
    final activeBg = isDark ? const Color(0xFF24242C) : Colors.white;
    final dividerColor = isDark
        ? const Color(0x22FFFFFF)
        : const Color(0xFFE5E7EB);
    final isWide = MediaQuery.sizeOf(context).width >= 760;

    bool isSelected(CategoryModel cat) =>
        (selectedCategoryId == null && cat.id == 1) ||
        selectedCategoryId == cat.id;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: isWide ? 24 : 12),
      decoration: BoxDecoration(
        color: stripBg,
        borderRadius: BorderRadius.circular(14),
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (isWide && categories.length <= 7) {
            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < categories.length; i++) ...[
                    if (i > 0)
                      VerticalDivider(
                        width: 1,
                        thickness: 1,
                        indent: 14,
                        endIndent: 14,
                        color: dividerColor,
                      ),
                    Expanded(
                      child: _buildTabItem(
                        context,
                        categories[i],
                        isSelected(categories[i]),
                        activeBg,
                        isWide: true,
                      ),
                    ),
                  ],
                ],
              ),
            );
          }

          return SizedBox(
            height: 90,
            child: _HorizontalWheelScroller(
              scrollbarPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 3,
              ),
              builder: (context, controller) => ListView.separated(
                controller: controller,
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.only(bottom: 10),
                itemCount: categories.length,
                separatorBuilder: (_, _) => VerticalDivider(
                  width: 1,
                  thickness: 1,
                  indent: 14,
                  endIndent: 14,
                  color: dividerColor,
                ),
                itemBuilder: (context, index) {
                  final cat = categories[index];
                  return SizedBox(
                    width: 96,
                    child: _buildTabItem(
                      context,
                      cat,
                      isSelected(cat),
                      activeBg,
                      isWide: false,
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTabItem(
    BuildContext context,
    CategoryModel cat,
    bool selected,
    Color activeBg, {
    required bool isWide,
  }) {
    final activeText = AppColors.textPrimaryOf(context);
    final inactiveText = AppColors.textSecondaryOf(context);

    return Material(
      color: selected ? activeBg : Colors.transparent,
      child: InkWell(
        onTap: () => onSelect(cat.id == 1 ? null : cat.id),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: 10,
            vertical: isWide ? 18 : 12,
          ),
          decoration: selected
              ? BoxDecoration(
                  color: activeBg,
                  border: Border(
                    bottom: BorderSide(
                      color: AppColors.primaryOf(context),
                      width: 2.5,
                    ),
                  ),
                )
              : null,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                iconBuilder(cat),
                size: isWide ? 26 : 22,
                color: selected ? AppColors.primaryOf(context) : inactiveText,
              ),
              const SizedBox(height: 6),
              Text(
                cat.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: isWide ? 13 : 11.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? activeText : inactiveText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lưới ảnh Bento tối màu theo phong cách Canon Việt Nam (ảnh chụp màn hình 3):
/// 1 thẻ dọc lớn bên trái + lưới 2x2 bên phải.
class CanonBentoGrid extends StatelessWidget {
  final ValueChanged<String> onKeywordTap;

  const CanonBentoGrid({super.key, required this.onKeywordTap});

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 760;

    final heroCard = _BentoCard(
      title: 'Máy ảnh ống kính rời',
      subtitle:
          'Linh hoạt thay đổi ống kính, mang đến sự sáng tạo và chất lượng hình ảnh chuyên nghiệp.',
      imageAsset: 'assets/images/bento_mirrorless.jpg',
      isLarge: true,
      onTap: () => onKeywordTap('máy ảnh'),
    );

    final smallCards = [
      _BentoCard(
        title: 'Máy ảnh du lịch',
        imageAsset: 'assets/images/bento_compact.jpg',
        onTap: () => onKeywordTap('du lịch'),
      ),
      _BentoCard(
        title: 'Ống kính',
        imageAsset: 'assets/images/bento_lens.jpg',
        onTap: () => onKeywordTap('ống kính'),
      ),
      _BentoCard(
        title: 'Đèn flash',
        imageAsset: 'assets/images/bento_flash.jpg',
        onTap: () => onKeywordTap('flash'),
      ),
      _BentoCard(
        title: 'Phụ kiện & Studio',
        imageAsset: 'assets/images/camerahub_welcome.jpg',
        onTap: () => onKeywordTap('phụ kiện'),
      ),
    ];

    if (isWide) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(24, 18, 24, 8),
        child: SizedBox(
          height: 460,
          child: Row(
            children: [
              Expanded(flex: 11, child: heroCard),
              const SizedBox(width: 16),
              Expanded(
                flex: 10,
                child: Column(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(child: smallCards[0]),
                          const SizedBox(width: 16),
                          Expanded(child: smallCards[1]),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(child: smallCards[2]),
                          const SizedBox(width: 16),
                          Expanded(child: smallCards[3]),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 4),
      child: Column(
        children: [
          SizedBox(height: 280, width: double.infinity, child: heroCard),
          const SizedBox(height: 12),
          SizedBox(
            height: 170,
            child: Row(
              children: [
                Expanded(child: smallCards[0]),
                const SizedBox(width: 12),
                Expanded(child: smallCards[1]),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 170,
            child: Row(
              children: [
                Expanded(child: smallCards[2]),
                const SizedBox(width: 12),
                Expanded(child: smallCards[3]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BentoCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String imageAsset;
  final bool isLarge;
  final VoidCallback onTap;

  const _BentoCard({
    required this.title,
    this.subtitle,
    required this.imageAsset,
    this.isLarge = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Material(
        color: const Color(0xFF0A0C12),
        child: InkWell(
          onTap: onTap,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(imageAsset, fit: BoxFit.cover),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: isLarge ? 0.40 : 0.25),
                      Colors.black.withValues(alpha: 0.86),
                    ],
                    stops: const [0.30, 0.65, 1.0],
                  ),
                ),
              ),
              Positioned(
                left: isLarge ? 28 : 14,
                right: isLarge ? 28 : 14,
                bottom: isLarge ? 30 : 18,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isLarge ? 26 : 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                        shadows: const [
                          Shadow(
                            color: Color(0xAA000000),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        subtitle!,
                        textAlign: TextAlign.center,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.88),
                          fontSize: 13.5,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
