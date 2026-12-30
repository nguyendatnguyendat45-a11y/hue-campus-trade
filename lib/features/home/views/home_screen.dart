import 'package:flutter/material.dart';

import '../../chatbot/views/faq_chatbot_screen.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/utils/error_formatter.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../cart/controllers/cart_controller.dart';
import '../../cart/views/cart_screen.dart';
import '../../chat/views/chat_list_screen.dart';
import '../../../core/widgets/app_effects.dart';
import '../../product/controllers/product_controller.dart';
import '../../product/models/category.dart';
import '../../product/models/product.dart';
import '../../product/views/post_product_screen.dart';
import '../../product/widgets/product_card.dart';
import '../../product/widgets/product_filter_sheet.dart';
import '../../profile/views/account_settings_screen.dart';
import '../../profile/views/my_products_screen.dart';
import '../../profile/views/saved_products_screen.dart';
import '../../info/views/user_guide_screen.dart';
import '../../admin/views/admin_portal_screen.dart';
import '../widgets/canon_home_sections.dart';

class HomeScreen extends ConsumerStatefulWidget {
  final bool isFromAdmin;
  const HomeScreen({super.key, this.isFromAdmin = false});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with WidgetsBindingObserver {
  int _currentIndex = 0;

  List<Widget> get _pages => [
    _HomeFeedView(onPostTap: () => setState(() => _currentIndex = 2)),
    const ChatListScreen(),
    const PostProductScreen(),
    const _NotificationsView(),
    const _ProfileView(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    Future.microtask(() {
      if (mounted) {
        ref.read(authControllerProvider).updateLastSeen();
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(authControllerProvider).updateLastSeen();
    }
  }

  Widget _buildAdminPreviewBanner() {
    return Container(
      width: double.infinity,
      color: AppColors.primaryDark,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            const Icon(
              Icons.admin_panel_settings,
              color: Colors.white,
              size: 18,
            ),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Chế độ xem trước: Chợ sinh viên (Tài khoản Quản trị viên)',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            TextButton.icon(
              style: TextButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primaryDark,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              icon: const Icon(Icons.arrow_back, size: 14),
              label: const Text(
                'Về Quản trị',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
              ),
              onPressed: () {
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                } else {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AdminPortalScreen(),
                    ),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWide = Responsive.isWide(context);
    final profile = ref.watch(currentProfileProvider).value;
    final showAdminBanner =
        widget.isFromAdmin ||
        (profile?.isAdmin == true && Navigator.canPop(context));

    Widget wrapWithBanner(Widget content) {
      if (!showAdminBanner) return content;
      return Column(
        children: [
          _buildAdminPreviewBanner(),
          Expanded(child: content),
        ],
      );
    }

    if (isWide) {
      return Scaffold(
        floatingActionButton: _currentIndex == 0
            ? FloatingActionButton(
                heroTag: 'faq_bot_fab_wide',
                tooltip: 'Trợ lý CameraHub',
                backgroundColor: AppColors.primaryOf(context),
                foregroundColor: Colors.white,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const FaqChatbotScreen()),
                  );
                },
                child: const Icon(Icons.smart_toy_outlined),
              )
            : null,
        body: wrapWithBanner(
          Column(
            children: [
              _WideTopNavHeader(
                currentIndex: _currentIndex,
                onDestinationSelected: (index) {
                  setState(() => _currentIndex = index);
                },
              ),
              Expanded(
                child: IndexedStack(index: _currentIndex, children: _pages),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: wrapWithBanner(
        IndexedStack(index: _currentIndex, children: _pages),
      ),
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton(
              heroTag: 'faq_bot_fab',
              tooltip: 'Trợ lý CameraHub',
              backgroundColor: AppColors.primaryOf(context),
              foregroundColor: Colors.white,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const FaqChatbotScreen()),
                );
              },
              child: const Icon(Icons.smart_toy_outlined),
            )
          : null,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surfaceOf(context),
          border: Border(top: BorderSide(color: AppColors.borderOf(context))),
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          height: 62,
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          indicatorColor: Colors.transparent,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          onDestinationSelected: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.storefront_outlined),
              selectedIcon: Icon(Icons.storefront),
              label: 'Trang chủ',
            ),
            NavigationDestination(
              icon: Icon(Icons.chat_bubble_outline),
              selectedIcon: Icon(Icons.chat_bubble),
              label: 'Tin nhắn',
            ),
            NavigationDestination(
              icon: Icon(Icons.add_circle, size: 32, color: AppColors.primary),
              selectedIcon: Icon(
                Icons.add_circle,
                size: 32,
                color: AppColors.primary,
              ),
              label: 'Đăng tin',
            ),
            NavigationDestination(
              icon: Icon(Icons.notifications_none),
              selectedIcon: Icon(Icons.notifications),
              label: 'Thông báo',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Tài khoản',
            ),
          ],
        ),
      ),
    );
  }
}

class _WideTopNavHeader extends ConsumerWidget {
  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;

  const _WideTopNavHeader({
    required this.currentIndex,
    required this.onDestinationSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = AppColors.isDark(context);
    final profileAsync = ref.watch(currentProfileProvider);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        border: Border(bottom: BorderSide(color: AppColors.borderOf(context))),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1320),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: SizedBox(
              height: 66,
              child: Row(
                children: [
                  // Logo đỏ kiểu Canon
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => onDestinationSelected(0),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 6,
                        horizontal: 4,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'CameraHub',
                            style: TextStyle(
                              fontFamily: 'Lora',
                              fontSize: 25,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryOf(context),
                              height: 1.0,
                              letterSpacing: -0.6,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Cho Niềm Vui Nhiếp Ảnh',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textSecondaryOf(context),
                              letterSpacing: 0.1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 28),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _navLink(context, 0, 'Trang chủ'),
                          _navLink(context, 1, 'Tin nhắn'),
                          _navLink(context, 2, 'Đăng tin', highlight: true),
                          _navLink(context, 3, 'Thông báo'),
                          _navLink(context, 4, 'Tài khoản'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  IconButton(
                    iconSize: 20,
                    color: AppColors.textSecondaryOf(context),
                    icon: const Icon(Icons.favorite_border),
                    tooltip: 'Yêu thích',
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SavedProductsScreen(),
                        ),
                      );
                    },
                  ),
                  Consumer(
                    builder: (context, ref, _) {
                      final cartCount = ref.watch(cartCountProvider);
                      return IconButton(
                        iconSize: 20,
                        color: AppColors.textSecondaryOf(context),
                        icon: Badge(
                          isLabelVisible: cartCount > 0,
                          label: Text('$cartCount'),
                          backgroundColor: AppColors.primaryOf(context),
                          child: const Icon(Icons.shopping_cart_outlined),
                        ),
                        tooltip: 'Giỏ hàng',
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const CartScreen(),
                            ),
                          );
                        },
                      );
                    },
                  ),
                  IconButton(
                    iconSize: 20,
                    color: AppColors.textSecondaryOf(context),
                    icon: Icon(
                      isDark
                          ? Icons.light_mode_outlined
                          : Icons.dark_mode_outlined,
                    ),
                    tooltip: isDark
                        ? 'Chuyển sang Giao diện Sáng'
                        : 'Chuyển sang Giao diện Tối',
                    onPressed: () => ref
                        .read(themeModeProvider.notifier)
                        .toggleTheme(context),
                  ),
                  const SizedBox(width: 4),
                  profileAsync.maybeWhen(
                    data: (profile) => InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => onDestinationSelected(4),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircleAvatar(
                              radius: 15,
                              backgroundColor: AppColors.primaryTintOf(context),
                              child: Icon(
                                Icons.person_outline,
                                size: 17,
                                color: AppColors.primaryOf(context),
                              ),
                            ),
                            if (profile?.fullName != null &&
                                profile!.fullName.isNotEmpty) ...[
                              const SizedBox(width: 8),
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 120,
                                ),
                                child: Text(
                                  profile.fullName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimaryOf(context),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    orElse: () => const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _navLink(
    BuildContext context,
    int index,
    String label, {
    bool highlight = false,
  }) {
    final isSelected = currentIndex == index;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => onDestinationSelected(index),
      child: Container(
        height: 66,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected
                  ? AppColors.primaryOf(context)
                  : Colors.transparent,
              width: 2.5,
            ),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? AppColors.textPrimaryOf(context)
                : highlight
                ? AppColors.primaryOf(context)
                : AppColors.textSecondaryOf(context),
          ),
        ),
      ),
    );
  }
}

class _HomeFeedView extends ConsumerStatefulWidget {
  /// Chuyển sang tab "Đăng tin" (dùng cho nút trên banner).
  final VoidCallback? onPostTap;

  const _HomeFeedView({this.onPostTap});

  @override
  ConsumerState<_HomeFeedView> createState() => _HomeFeedViewState();
}

/// Chọn biểu tượng cho từng danh mục dựa trên tên (hỗ trợ cả danh mục CameraHub và danh mục cũ).
IconData _categoryIcon(CategoryModel cat) {
  final n = cat.name.toLowerCase();
  if (n.contains('tất cả')) return Icons.grid_view_rounded;
  if (n.contains('máy ảnh') || n.contains('camera')) {
    return Icons.photo_camera_outlined;
  }
  if (n.contains('ống kính') || n.contains('lens')) {
    return Icons.camera_outlined;
  }
  if (n.contains('flash') || n.contains('đèn')) {
    return Icons.flash_on_outlined;
  }
  if (n.contains('máy quay') || n.contains('quay phim') || n.contains('video')) {
    return Icons.videocam_outlined;
  }
  if (n.contains('máy in')) return Icons.print_outlined;
  if (n.contains('máy quét') || n.contains('scan')) {
    return Icons.document_scanner_outlined;
  }
  if (n.contains('phụ kiện') || n.contains('túi')) {
    return Icons.business_center_outlined;
  }
  if (n.contains('tặng') || n.contains('0đ')) {
    return Icons.volunteer_activism_outlined;
  }
  if (n.contains('sách') || n.contains('giáo trình')) {
    return Icons.menu_book_outlined;
  }
  if (n.contains('điện tử')) return Icons.devices_other_outlined;
  if (n.contains('phòng trọ') || n.contains('nội thất')) {
    return Icons.chair_outlined;
  }
  if (n.contains('dụng cụ') || n.contains('học tập')) {
    return Icons.edit_outlined;
  }
  return Icons.category_outlined;
}

class _HomeFeedViewState extends ConsumerState<_HomeFeedView> {
  final _searchController = TextEditingController();
  final GlobalKey _gridHeaderKey = GlobalKey();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _submitSearch([String? value]) {
    final text = value ?? _searchController.text;
    ref.read(searchQueryProvider.notifier).setSearch(text);
  }

  void _searchKeywordAndScroll(String keyword) {
    _searchController.text = keyword;
    ref.read(selectedCategoryProvider.notifier).setCategory(null);
    ref.read(searchQueryProvider.notifier).setSearch(keyword);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _scrollToGrid();
    });
  }

  void _scrollToGrid() {
    final ctx = _gridHeaderKey.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      alignment: 0.08,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  void _selectCategoryAndScroll(int? categoryId) {
    ref.read(selectedCategoryProvider.notifier).setCategory(categoryId);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _scrollToGrid();
    });
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productsProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final selectedCategoryId = ref.watch(selectedCategoryProvider);
    final filter = ref.watch(productFilterProvider);
    final filterNotifier = ref.read(productFilterProvider.notifier);
    final isWide = Responsive.isWide(context);
    final isFiltering =
        filter.hasActiveFilter ||
        ref.watch(searchQueryProvider).trim().isNotEmpty ||
        selectedCategoryId != null ||
        ref.watch(selectedPostTypeProvider) != null;

    return Scaffold(
      backgroundColor: AppColors.backgroundOf(context),
      body: RefreshIndicator(
        color: AppColors.primaryOf(context),
        onRefresh: () async {
          ref.invalidate(productsProvider);
          ref.invalidate(categoriesProvider);
        },
        child: CustomScrollView(
          key: const PageStorageKey<String>('home_feed_scroll_view'),
          slivers: [
            // 1. Thanh header phụ màu trắng ghim trên cùng (tìm kiếm + lọc + quick links giống Canon)
            _buildHeader(context, filter, categoriesAsync, selectedCategoryId),

            // Bộ lọc đang áp dụng (nếu có)
            if (filter.hasActiveFilter ||
                ref.watch(searchQueryProvider).trim().isNotEmpty)
              SliverToBoxAdapter(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1280),
                    child: _buildActiveFilters(context, filter, filterNotifier),
                  ),
                ),
              ),

            // 2. Hero Banner Đỏ Canon toàn màn hình (ảnh chụp màn hình 1)
            SliverToBoxAdapter(
              child: CanonHeroCarousel(
                onPostTap: widget.onPostTap,
                onSearchTag: _searchKeywordAndScroll,
                onExploreTap: _scrollToGrid,
              ),
            ),

            // 3. 3 thẻ đối tượng người dùng bo góc tối màu (ảnh chụp màn hình 2 trên)
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1280),
                  child: CanonAudienceCards(
                    onBeginnerTap: () => _scrollToGrid(),
                    onProTap: () => _searchKeywordAndScroll('máy ảnh'),
                    onStudioTap: () => _searchKeywordAndScroll('ống kính'),
                  ),
                ),
              ),
            ),

            // 4. Mục "Sản phẩm nổi bật" (ảnh chụp màn hình 2 dưới)
            if (!isFiltering)
              ..._buildFeaturedSlivers(context, productsAsync, isWide),

            // 5. Thanh tab danh mục xám nhạt + Lưới Bento tối màu (ảnh chụp màn hình 3)
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1280),
                  child: Padding(
                    padding: EdgeInsets.only(top: isWide ? 40 : 28),
                    child: Column(
                      children: [
                        categoriesAsync.when(
                          data: (categories) => CanonCategoryTabStrip(
                            categories: categories,
                            selectedCategoryId: selectedCategoryId,
                            onSelect: _selectCategoryAndScroll,
                            iconBuilder: _categoryIcon,
                          ),
                          loading: () => const SizedBox.shrink(),
                          error: (_, _) => const SizedBox.shrink(),
                        ),
                        CanonBentoGrid(
                          onKeywordTap: _searchKeywordAndScroll,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // 6. Danh mục tất cả sản phẩm + chip loại tin
            ..._buildCatalogSlivers(context, productsAsync, isWide),

            const SliverToBoxAdapter(child: SizedBox(height: 92)),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // HEADER TRẮNG TỐI GIẢN (kiểu Canon Việt Nam 2 tầng)
  // ---------------------------------------------------------------------------
  Widget _buildHeader(
    BuildContext context,
    ProductFilter filter,
    AsyncValue<List<CategoryModel>> categoriesAsync,
    int? selectedCategoryId,
  ) {
    final isDark = AppColors.isDark(context);
    final isWide = Responsive.isWide(context);

    return SliverAppBar(
      pinned: true,
      automaticallyImplyLeading: false,
      centerTitle: false,
      toolbarHeight: isWide ? 56 : 60,
      titleSpacing: isWide ? 24 : 12,
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: AppColors.surfaceOf(context),
      surfaceTintColor: Colors.transparent,
      shape: Border(bottom: BorderSide(color: AppColors.borderOf(context))),
      title: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: Row(
            children: [
              if (!isWide) ...[
                Text(
                  'CameraHub',
                  style: TextStyle(
                    fontFamily: 'Lora',
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryOf(context),
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(width: 10),
              ] else ...[
                Expanded(
                  child: categoriesAsync.when(
                    data: (cats) => SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final cat in cats.take(6))
                            Padding(
                              padding: const EdgeInsets.only(right: 20),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(6),
                                onTap: () => _selectCategoryAndScroll(
                                  cat.id == 1 ? null : cat.id,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 6,
                                    horizontal: 2,
                                  ),
                                  child: Text(
                                    cat.name,
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight:
                                          ((selectedCategoryId == null &&
                                                      cat.id == 1) ||
                                                  selectedCategoryId == cat.id)
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                      color:
                                          ((selectedCategoryId == null &&
                                                      cat.id == 1) ||
                                                  selectedCategoryId == cat.id)
                                              ? AppColors.primaryOf(context)
                                              : AppColors.textPrimaryOf(
                                                  context,
                                                ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    loading: () => const SizedBox.shrink(),
                    error: (_, _) => const SizedBox.shrink(),
                  ),
                ),
                const SizedBox(width: 16),
              ],

              // Ô tìm kiếm pill tinh gọn
              Flexible(
                flex: isWide ? 0 : 1,
                child: SizedBox(
                  width: isWide ? 280 : double.infinity,
                  height: 38,
                  child: ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _searchController,
                    builder: (context, value, _) {
                      return TextField(
                        controller: _searchController,
                        textInputAction: TextInputAction.search,
                        style: const TextStyle(fontSize: 13),
                        decoration: InputDecoration(
                          hintText: isWide
                              ? 'Tìm máy ảnh, ống kính, đèn flash...'
                              : 'Tìm máy ảnh, lens...',
                          hintStyle: TextStyle(
                            fontSize: 13,
                            color: AppColors.textMutedOf(context),
                          ),
                          isDense: true,
                          filled: true,
                          fillColor: AppColors.searchFillOf(context),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 9,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: BorderSide(
                              color: AppColors.primaryOf(context),
                              width: 1,
                            ),
                          ),
                          suffixIconConstraints: const BoxConstraints(
                            minWidth: 34,
                            minHeight: 34,
                          ),
                          suffixIcon: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (value.text.isNotEmpty)
                                InkWell(
                                  borderRadius: BorderRadius.circular(18),
                                  onTap: () {
                                    _searchController.clear();
                                    ref
                                        .read(searchQueryProvider.notifier)
                                        .setSearch('');
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.all(5),
                                    child: Icon(
                                      Icons.clear,
                                      size: 16,
                                      color: AppColors.textMutedOf(context),
                                    ),
                                  ),
                                ),
                              InkWell(
                                borderRadius: BorderRadius.circular(18),
                                onTap: () {
                                  _submitSearch();
                                  _scrollToGrid();
                                },
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    4,
                                    5,
                                    10,
                                    5,
                                  ),
                                  child: Icon(
                                    Icons.search_rounded,
                                    size: 19,
                                    color: AppColors.textSecondaryOf(context),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        onSubmitted: (val) {
                          _submitSearch(val);
                          _scrollToGrid();
                        },
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Nút Bộ lọc nâng cao
              Stack(
                clipBehavior: Clip.none,
                children: [
                  IconButton(
                    tooltip: 'Bộ lọc nâng cao',
                    icon: const Icon(Icons.tune_rounded, size: 20),
                    onPressed: () => ProductFilterSheet.show(context),
                    style: IconButton.styleFrom(
                      fixedSize: const Size(38, 38),
                      backgroundColor: filter.hasActiveFilter
                          ? AppColors.primaryTintOf(context)
                          : AppColors.searchFillOf(context),
                      foregroundColor: filter.hasActiveFilter
                          ? AppColors.primaryOf(context)
                          : AppColors.textPrimaryOf(context),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: filter.hasActiveFilter
                              ? AppColors.primaryOf(context)
                              : Colors.transparent,
                        ),
                      ),
                    ),
                  ),
                  if (filter.activeFilterCount > 0)
                    Positioned(
                      top: -2,
                      right: -2,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: AppColors.primaryOf(context),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.surfaceOf(context),
                            width: 1.5,
                          ),
                        ),
                        child: Text(
                          '${filter.activeFilterCount}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),

              if (!isWide) ...[
                const SizedBox(width: 2),
                Consumer(
                  builder: (context, ref, _) {
                    final cartCount = ref.watch(cartCountProvider);
                    return IconButton(
                      visualDensity: VisualDensity.compact,
                      iconSize: 19,
                      color: AppColors.textSecondaryOf(context),
                      icon: Badge(
                        isLabelVisible: cartCount > 0,
                        label: Text('$cartCount'),
                        backgroundColor: AppColors.primaryOf(context),
                        child: const Icon(Icons.shopping_cart_outlined),
                      ),
                      tooltip: 'Giỏ hàng',
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const CartScreen()),
                        );
                      },
                    );
                  },
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  iconSize: 19,
                  color: AppColors.textSecondaryOf(context),
                  icon: Icon(
                    isDark
                        ? Icons.light_mode_outlined
                        : Icons.dark_mode_outlined,
                  ),
                  tooltip: isDark
                      ? 'Chuyển sang Giao diện Sáng'
                      : 'Chuyển sang Giao diện Tối',
                  onPressed: () =>
                      ref.read(themeModeProvider.notifier).toggleTheme(context),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // BỘ LỌC ĐANG ÁP DỤNG
  // ---------------------------------------------------------------------------
  Widget _buildActiveFilters(
    BuildContext context,
    ProductFilter filter,
    ProductFilterNotifier filterNotifier,
  ) {
    final primary = AppColors.primaryOf(context);
    final query = ref.watch(searchQueryProvider).trim();

    Widget chip(String label, VoidCallback onDeleted) {
      return Padding(
        padding: const EdgeInsets.only(right: 6),
        child: InputChip(
          label: Text(label, style: const TextStyle(fontSize: 11.5)),
          onDeleted: onDeleted,
          deleteIconColor: primary,
          visualDensity: VisualDensity.compact,
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
      child: Row(
        children: [
          Icon(Icons.filter_alt_outlined, size: 16, color: primary),
          const SizedBox(width: 6),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  if (query.isNotEmpty)
                    chip('Từ khóa: "$query"', () {
                      _searchController.clear();
                      ref.read(searchQueryProvider.notifier).setSearch('');
                    }),
                  if (filter.brand != null)
                    chip(
                      'Hãng: ${filter.brand!}',
                      () => filterNotifier.setBrand(null),
                    ),
                  if (filter.postType != null)
                    chip(
                      PostType.fromCode(filter.postType).label,
                      () => filterNotifier.setPostType(null),
                    ),
                  if (filter.priceRange != PriceRangeFilter.all)
                    chip(
                      filter.priceRange.label,
                      () => filterNotifier.setPriceRange(PriceRangeFilter.all),
                    ),
                  if (filter.sortOrder != ProductSortOrder.newest)
                    chip(
                      filter.sortOrder.label,
                      () =>
                          filterNotifier.setSortOrder(ProductSortOrder.newest),
                    ),
                ],
              ),
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            onPressed: () {
              filterNotifier.reset();
              _searchController.clear();
              ref.read(searchQueryProvider.notifier).setSearch('');
            },
            child: Text(
              'Xóa lọc',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.errorOf(context),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // "Sản phẩm nổi bật" (ảnh chụp màn hình 2 dưới - lưới 3 cột trên web, 2 cột mobile)
  // ---------------------------------------------------------------------------
  List<Widget> _buildFeaturedSlivers(
    BuildContext context,
    AsyncValue<List<ProductModel>> productsAsync,
    bool isWide,
  ) {
    final horizontalPad = isWide ? 24.0 : 12.0;

    return productsAsync.when<List<Widget>>(
      data: (products) {
        if (products.isEmpty) return const [];
        final featuredCount = isWide ? 3 : 4;
        final featured = products.take(featuredCount).toList();

        return [
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1280),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPad,
                    isWide ? 44 : 28,
                    horizontalPad,
                    isWide ? 24 : 14,
                  ),
                  child: Text(
                    'Sản phẩm nổi bật',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: isWide ? 32 : 22,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimaryOf(context),
                      letterSpacing: -0.4,
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1280),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                  child: isWide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (var i = 0; i < featured.length; i++) ...[
                              if (i > 0) const SizedBox(width: 20),
                              Expanded(
                                child: FadeSlideIn(
                                  delay: Duration(milliseconds: 55 * i),
                                  child: ProductCard(product: featured[i]),
                                ),
                              ),
                            ],
                          ],
                        )
                      : AlignedGridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 2,
                          mainAxisSpacing: 14,
                          crossAxisSpacing: 12,
                          itemCount: featured.length,
                          itemBuilder: (context, index) => FadeSlideIn(
                            delay: Duration(milliseconds: 50 * index),
                            child: ProductCard(product: featured[index]),
                          ),
                        ),
                ),
              ),
            ),
          ),
        ];
      },
      loading: () => [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              horizontalPad,
              isWide ? 44 : 28,
              horizontalPad,
              isWide ? 24 : 14,
            ),
            child: Text(
              'Sản phẩm nổi bật',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: isWide ? 32 : 22,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimaryOf(context),
                letterSpacing: -0.4,
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1280),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                child: SizedBox(
                  height: isWide ? 380 : 250,
                  child: Row(
                    children: [
                      for (var i = 0; i < (isWide ? 3 : 2); i++) ...[
                        if (i > 0) const SizedBox(width: 16),
                        const Expanded(child: ProductCardSkeleton()),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
      error: (_, _) => const [],
    );
  }

  // ---------------------------------------------------------------------------
  // DANH SÁCH TẤT CẢ SẢN PHẨM
  // ---------------------------------------------------------------------------
  List<Widget> _buildCatalogSlivers(
    BuildContext context,
    AsyncValue<List<ProductModel>> productsAsync,
    bool isWide,
  ) {
    final horizontalPad = isWide ? 24.0 : 12.0;
    final catalogHeader = SliverToBoxAdapter(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: Padding(
            key: _gridHeaderKey,
            padding: EdgeInsets.fromLTRB(
              horizontalPad,
              isWide ? 44 : 28,
              horizontalPad,
              isWide ? 24 : 16,
            ),
            child: Text(
              'Tất cả sản phẩm',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: isWide ? 30 : 21,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimaryOf(context),
                letterSpacing: -0.3,
              ),
            ),
          ),
        ),
      ),
    );

    return productsAsync.when<List<Widget>>(
      data: (products) {
        if (products.isEmpty) {
          return [
            catalogHeader,
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 48,
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppColors.searchFillOf(context),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.photo_camera_outlined,
                        size: 38,
                        color: AppColors.textMutedOf(context),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Không tìm thấy sản phẩm phù hợp',
                      style: TextStyle(
                        fontSize: 15.5,
                        color: AppColors.textPrimaryOf(context),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Thử đổi từ khóa hoặc xóa bộ lọc để xem toàn bộ máy ảnh và ống kính!',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondaryOf(context),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton(
                      onPressed: () {
                        ref.read(productFilterProvider.notifier).reset();
                        ref
                            .read(selectedCategoryProvider.notifier)
                            .setCategory(null);
                        ref
                            .read(selectedPostTypeProvider.notifier)
                            .setPostType(null);
                        _searchController.clear();
                        ref.read(searchQueryProvider.notifier).setSearch('');
                      },
                      child: const Text('Xem tất cả sản phẩm'),
                    ),
                  ],
                ),
              ),
            ),
          ];
        }

        final cols = isWide
            ? (MediaQuery.sizeOf(context).width >= 1200 ? 4 : 3)
            : 2;

        return [
          catalogHeader,
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1280),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                  child: AlignedGridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: cols,
                    mainAxisSpacing: isWide ? 24 : 16,
                    crossAxisSpacing: isWide ? 20 : 12,
                    itemCount: products.length,
                    itemBuilder: (context, index) => FadeSlideIn(
                      delay: Duration(milliseconds: 35 * (index % 8)),
                      child: ProductCard(product: products[index]),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ];
      },
      loading: () => [
        catalogHeader,
        SliverToBoxAdapter(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1280),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                child: GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: isWide ? 3 : 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 0.68,
                  children: List.generate(
                    6,
                    (_) => const ProductCardSkeleton(),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
      error: (err, _) => [
        catalogHeader,
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              children: [
                Icon(
                  Icons.error_outline,
                  size: 36,
                  color: AppColors.errorOf(context),
                ),
                const SizedBox(height: 12),
                Text(
                  ErrorFormatter.format(err),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondaryOf(context)),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () => ref.invalidate(productsProvider),
                  icon: const Icon(Icons.refresh, size: 16),
                  label: const Text('Thử lại'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ProfileView extends ConsumerWidget {
  const _ProfileView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(currentProfileProvider);
    final user = ref.watch(supabaseClientProvider).auth.currentUser;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hồ sơ của tôi'),
        actions: [
          IconButton(
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              size: 21,
            ),
            tooltip: isDark
                ? 'Chuyển sang Giao diện Sáng'
                : 'Chuyển sang Giao diện Tối',
            onPressed: () =>
                ref.read(themeModeProvider.notifier).toggleTheme(context),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ResponsiveCenterBox(
        maxWidth: 800,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Student Profile Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceOf(context),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.borderOf(context),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AppColors.primaryTintOf(context),
                    child: Icon(
                      Icons.person_outline,
                      size: 32,
                      color: AppColors.primaryOf(context),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: profileAsync.when(
                      data: (profile) => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  profile?.fullName ??
                                      user?.email ??
                                      'Sinh viên',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimaryOf(context),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (profile?.isStudentVerified == true) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryTintOf(context),
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(
                                      color: AppColors.primaryLightOf(context),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.verified,
                                        size: 12,
                                        color: AppColors.primaryOf(context),
                                      ),
                                      const SizedBox(width: 3),
                                      Text(
                                        'Đã xác thực SV Huế',
                                        style: TextStyle(
                                          color: AppColors.primaryDarkOf(
                                            context,
                                          ),
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            profile?.university ?? 'Chưa cập nhật trường',
                            style: TextStyle(
                              color: AppColors.textSecondaryOf(context),
                              fontSize: 13,
                            ),
                          ),
                          if (profile?.studentId != null &&
                              profile!.studentId!.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Container(
                              margin: const EdgeInsets.only(top: 4),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primaryTintOf(context),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                  color: AppColors.primaryLightOf(context),
                                ),
                              ),
                              child: Text(
                                'MSSV: ${profile.studentId}',
                                style: TextStyle(
                                  color: AppColors.primaryDarkOf(context),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      loading: () => const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      error: (error, stackTrace) => Text(user?.email ?? ''),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Admin Portal Entry (Chỉ hiện khi tài khoản có role == 'admin')
            ref
                .watch(currentProfileProvider)
                .when(
                  data: (profile) {
                    if (profile?.isAdmin == true) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Material(
                          color: AppColors.primaryTintOf(context),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(
                              color: AppColors.primaryOf(context),
                              width: 1.2,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: ListTile(
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.primaryOf(context),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.admin_panel_settings,
                                color: Colors.white,
                                size: 22,
                              ),
                            ),
                            title: Text(
                              'Bảng điều khiển Quản trị viên (Admin)',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                                color: AppColors.primaryDarkOf(context),
                              ),
                            ),
                            subtitle: Text(
                              'Thống kê ĐH Huế, duyệt báo cáo vi phạm, quản lý sinh viên',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondaryOf(context),
                              ),
                            ),
                            trailing: Icon(
                              Icons.arrow_forward_ios,
                              size: 14,
                              color: AppColors.primaryOf(context),
                            ),
                            onTap: () {
                              if (Navigator.canPop(context)) {
                                Navigator.pop(context);
                              } else {
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const AdminPortalScreen(),
                                  ),
                                );
                              }
                            },
                          ),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                  loading: () => const SizedBox.shrink(),
                  error: (err, stack) => const SizedBox.shrink(),
                ),

            // Action Menu Container
            Material(
              color: AppColors.surfaceOf(context),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: AppColors.borderOf(context), width: 1),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(
                      Icons.inventory_2_outlined,
                      color: AppColors.textSecondary,
                      size: 22,
                    ),
                    title: const Text(
                      'Tin đăng của tôi',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.chevron_right,
                      color: AppColors.textMuted,
                      size: 20,
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MyProductsScreen(),
                        ),
                      );
                    },
                  ),
                  const Divider(),
                  Consumer(
                    builder: (context, ref, _) {
                      final cartCount = ref.watch(cartCountProvider);
                      return ListTile(
                        leading: const Icon(
                          Icons.shopping_cart_outlined,
                          color: AppColors.textSecondary,
                          size: 22,
                        ),
                        title: const Text(
                          'Giỏ hàng',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (cartCount > 0)
                              Container(
                                margin: const EdgeInsets.only(right: 6),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryTintOf(context),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '$cartCount',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primaryOf(context),
                                  ),
                                ),
                              ),
                            const Icon(
                              Icons.chevron_right,
                              color: AppColors.textMuted,
                              size: 20,
                            ),
                          ],
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const CartScreen(),
                            ),
                          );
                        },
                      );
                    },
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(
                      Icons.favorite_border,
                      color: AppColors.textSecondary,
                      size: 22,
                    ),
                    title: const Text(
                      'Yêu thích',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.chevron_right,
                      color: AppColors.textMuted,
                      size: 20,
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SavedProductsScreen(),
                        ),
                      );
                    },
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(
                      Icons.settings_outlined,
                      color: AppColors.textSecondary,
                      size: 22,
                    ),
                    title: const Text(
                      'Cài đặt tài khoản',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.chevron_right,
                      color: AppColors.textMuted,
                      size: 20,
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AccountSettingsScreen(),
                        ),
                      );
                    },
                  ),
                  const Divider(),
                  ListTile(
                    leading: Icon(
                      isDark ? Icons.dark_mode : Icons.dark_mode_outlined,
                      color: isDark
                          ? AppColorsDark.primary
                          : AppColors.textSecondary,
                      size: 22,
                    ),
                    title: const Text(
                      'Chế độ giao diện',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    subtitle: Text(
                      themeMode == ThemeMode.system
                          ? 'Tự động (Theo hệ thống)'
                          : (themeMode == ThemeMode.dark
                                ? 'Giao diện Tối (Deep Navy)'
                                : 'Giao diện Sáng (Hairline Flat)'),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.chevron_right,
                      color: AppColors.textMuted,
                      size: 20,
                    ),
                    onTap: () => _showThemeModeDialog(context, ref),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(
                      Icons.menu_book_outlined,
                      color: AppColors.textSecondary,
                      size: 22,
                    ),
                    title: const Text(
                      'Hướng dẫn sử dụng & Mẹo an toàn',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.chevron_right,
                      color: AppColors.textMuted,
                      size: 20,
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const UserGuideScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Logout Button
            OutlinedButton.icon(
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    backgroundColor: AppColors.surfaceOverlayOf(ctx),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: AppColors.borderOf(ctx),
                        width: 1,
                      ),
                    ),
                    title: Row(
                      children: [
                        Icon(
                          Icons.logout,
                          color: AppColors.errorOf(ctx),
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Xác nhận đăng xuất',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimaryOf(ctx),
                          ),
                        ),
                      ],
                    ),
                    content: Text(
                      'Bạn có chắc chắn muốn đăng xuất khỏi CampusTrade không?',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondaryOf(ctx),
                      ),
                    ),
                    actions: [
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 42),
                                side: BorderSide(
                                  color: AppColors.borderOf(ctx),
                                ),
                                foregroundColor: AppColors.textSecondaryOf(ctx),
                              ),
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text('Hủy'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.errorBgOf(ctx),
                                foregroundColor: AppColors.errorOf(ctx),
                                minimumSize: const Size(0, 42),
                              ),
                              onPressed: () => Navigator.pop(ctx, true),
                              child: const Text('Đăng xuất'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );

                if (confirm == true) {
                  await ref.read(authControllerProvider).signOut();
                  if (context.mounted) {
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  }
                }
              },
              icon: const Icon(Icons.logout, color: AppColors.error, size: 18),
              label: const Text(
                'Đăng xuất',
                style: TextStyle(
                  color: AppColors.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.error, width: 1),
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showThemeModeDialog(BuildContext context, WidgetRef ref) {
    final currentMode = ref.read(themeModeProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(
              Icons.palette_outlined,
              size: 22,
              color: isDark ? AppColorsDark.primary : AppColors.primary,
            ),
            const SizedBox(width: 10),
            const Text(
              'Chế độ giao diện',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.light_mode, color: Color(0xFFD97706)),
              title: const Text(
                'Sáng (Light Mode)',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
              subtitle: const Text(
                'Phong cách Hairline Flat tinh tế',
                style: TextStyle(fontSize: 12),
              ),
              trailing: currentMode == ThemeMode.light
                  ? const Icon(
                      Icons.check_circle,
                      color: AppColors.primary,
                      size: 20,
                    )
                  : null,
              onTap: () {
                ref
                    .read(themeModeProvider.notifier)
                    .setThemeMode(ThemeMode.light);
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.dark_mode,
                color: AppColorsDark.primary,
              ),
              title: const Text(
                'Tối (Dark Mode)',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
              subtitle: const Text(
                'Phong cách Very Dark Navy êm mắt',
                style: TextStyle(fontSize: 12),
              ),
              trailing: currentMode == ThemeMode.dark
                  ? const Icon(
                      Icons.check_circle,
                      color: AppColorsDark.primary,
                      size: 20,
                    )
                  : null,
              onTap: () {
                ref
                    .read(themeModeProvider.notifier)
                    .setThemeMode(ThemeMode.dark);
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.settings_system_daydream,
                color: AppColors.textSecondary,
              ),
              title: const Text(
                'Theo hệ thống',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
              subtitle: const Text(
                'Tự động đổi theo cài đặt thiết bị',
                style: TextStyle(fontSize: 12),
              ),
              trailing: currentMode == ThemeMode.system
                  ? const Icon(
                      Icons.check_circle,
                      color: AppColors.primary,
                      size: 20,
                    )
                  : null,
              onTap: () {
                ref
                    .read(themeModeProvider.notifier)
                    .setThemeMode(ThemeMode.system);
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }
}

class _NotificationsView extends StatelessWidget {
  const _NotificationsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Thông báo')),
      body: ResponsiveCenterBox(
        maxWidth: 800,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildNotificationItem(
              context,
              icon: Icons.camera_alt_rounded,
              iconBg: AppColors.primaryTintOf(context),
              iconColor: AppColors.primaryOf(context),
              title: 'Chào mừng bạn đến với CameraHub!',
              content:
                  'Nền tảng mua bán, trao đổi máy ảnh, ống kính và phụ kiện nhiếp ảnh uy tín dành cho cộng đồng nhiếp ảnh.',
              time: 'Hôm nay',
              isUnread: true,
            ),
            const SizedBox(height: 12),
            _buildNotificationItem(
              context,
              icon: Icons.security_rounded,
              iconBg: AppColors.successBgOf(context),
              iconColor: AppColors.successOf(context),
              title: 'Mẹo an toàn khi giao dịch trực tiếp',
              content:
                  'Khuyến nghị hẹn gặp tại quán cà phê, trung tâm thương mại hoặc nơi công cộng để test máy và ống kính trực tiếp.',
              time: 'Hôm qua',
              isUnread: false,
            ),
            const SizedBox(height: 12),
            _buildNotificationItem(
              context,
              icon: Icons.policy_outlined,
              iconBg: AppColors.warningBgOf(context),
              iconColor: AppColors.warningOf(context),
              title: 'Lưu ý kiểm tra thiết bị trước khi mua',
              content:
                  'Tuyệt đối không chuyển tiền cọc trước qua mạng cho người lạ. Hãy kiểm tra kỹ cảm biến, màn trập và lấy nét trước khi thanh toán.',
              time: '3 ngày trước',
              isUnread: false,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationItem(
    BuildContext context, {
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String content,
    required String time,
    required bool isUnread,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isUnread
              ? AppColors.primaryLightOf(context)
              : AppColors.borderOf(context),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isUnread
                              ? FontWeight.w700
                              : FontWeight.w600,
                          color: AppColors.textPrimaryOf(context),
                        ),
                      ),
                    ),
                    if (isUnread)
                      Container(
                        margin: const EdgeInsets.only(top: 4, left: 6),
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: AppColors.primaryOf(context),
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  content,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondaryOf(context),
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  time,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
