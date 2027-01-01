import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/services/student_card_storage.dart';
import '../../../core/utils/error_formatter.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../chat/controllers/chat_controller.dart';
import '../../chat/views/chat_detail_screen.dart';
import '../../chat/views/chat_list_screen.dart';
import '../../home/views/home_screen.dart';
import '../../product/views/product_detail_screen.dart';
import '../../profile/models/user_profile.dart';
import '../controllers/admin_controller.dart';

class AdminPortalScreen extends ConsumerStatefulWidget {
  const AdminPortalScreen({super.key});

  @override
  ConsumerState<AdminPortalScreen> createState() => _AdminPortalScreenState();
}

class _AdminPortalScreenState extends ConsumerState<AdminPortalScreen> {
  final _searchController = TextEditingController();
  bool _onlyBanned = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _confirmSignOut(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.logout, color: AppColors.error, size: 20),
            SizedBox(width: 8),
            Text(
              'Đăng xuất Quản trị viên',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: const Text(
          'Bạn có chắc chắn muốn đăng xuất khỏi Cổng Quản trị viên CameraHub không?',
          style: TextStyle(fontSize: 13),
        ),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    side: BorderSide(color: AppColors.borderOf(context)),
                    foregroundColor: AppColors.textSecondaryOf(context),
                  ),
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Hủy'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.error,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 44),
                  ),
                  onPressed: () async {
                    Navigator.pop(ctx);
                    await ref.read(authControllerProvider).signOut();
                  },
                  child: const Text('Đăng xuất'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pendingVerificationsCount =
        ref.watch(adminPendingVerificationsProvider).value?.length ?? 0;
    final isMobile = Responsive.isMobile(context);

    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.admin_panel_settings,
                color: AppColors.primaryOf(context),
                size: 24,
              ),
              const SizedBox(width: 8),
              const Text(
                'Quản trị CameraHub',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          actions: [
            FilledButton.tonalIcon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const HomeScreen(isFromAdmin: true),
                  ),
                );
              },
              icon: const Icon(Icons.storefront_outlined, size: 16),
              label: const Text(
                'Xem Chợ',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primaryTintOf(context),
                foregroundColor: AppColors.primaryDarkOf(context),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 10,
                ),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
            const SizedBox(width: 4),
            IconButton(
              icon: Icon(Icons.logout, color: AppColors.errorOf(context)),
              tooltip: 'Đăng xuất',
              onPressed: () => _confirmSignOut(context),
            ),
            const SizedBox(width: 8),
          ],
          bottom: TabBar(
            isScrollable: isMobile,
            tabAlignment: isMobile ? TabAlignment.start : TabAlignment.fill,
            indicatorColor: AppColors.primaryOf(context),
            indicatorWeight: 3,
            labelColor: AppColors.primaryOf(context),
            unselectedLabelColor: AppColors.textSecondaryOf(context),
            labelStyle: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
            unselectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 13,
            ),
            tabs: [
              const Tab(
                icon: Icon(Icons.analytics_outlined, size: 18),
                text: 'Thống kê',
                iconMargin: EdgeInsets.only(bottom: 2),
              ),
              const Tab(
                icon: Icon(Icons.chat_bubble_outline, size: 18),
                text: 'Tin nhắn',
                iconMargin: EdgeInsets.only(bottom: 2),
              ),
              Tab(
                iconMargin: const EdgeInsets.only(bottom: 2),
                icon: const Icon(Icons.verified_user_outlined, size: 18),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Duyệt xác minh'),
                    if (pendingVerificationsCount > 0) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.warningOf(context),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '$pendingVerificationsCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Tab(
                icon: Icon(Icons.report_problem_outlined, size: 18),
                text: 'Báo cáo',
                iconMargin: EdgeInsets.only(bottom: 2),
              ),
              const Tab(
                icon: Icon(Icons.people_outline, size: 18),
                text: 'Thành viên',
                iconMargin: EdgeInsets.only(bottom: 2),
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            const _AnalyticsTab(),
            const ChatListScreen(showAppBar: false),
            const _VerificationsTab(),
            _ReportsTab(),
            _UsersTab(
              searchController: _searchController,
              onlyBanned: _onlyBanned,
              onToggleBanned: (val) {
                setState(() => _onlyBanned = val);
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ----------------------------------------------------
// TAB 1: THỐNG KÊ (ANALYTICS)
// ----------------------------------------------------
class _AnalyticsTab extends ConsumerWidget {
  const _AnalyticsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(adminStatsProvider);

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(adminStatsProvider);
      },
      child: statsAsync.when(
        data: (stats) {
          final totalUsers = stats['total_users'] ?? 0;
          final bannedUsers = stats['banned_users'] ?? 0;
          final totalProducts = stats['total_products'] ?? 0;
          final activeProducts = stats['active_products'] ?? 0;
          final soldProducts = stats['sold_products'] ?? 0;
          final pendingReports = stats['pending_reports'] ?? 0;
          final uniStats = (stats['university_stats'] as List?) ?? [];

          return ResponsiveCenterBox(
            maxWidth: 1100,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Admin Identity Banner
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.primaryDark, AppColors.primary],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.shield_outlined,
                            color: Colors.white,
                            size: 30,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Text(
                                    'CỔNG QUẢN TRỊ VIÊN',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.secondary,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const Text(
                                      'ADMIN CAMERAHUB',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 9,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'CameraHub - Quản trị hệ thống',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Tài khoản: ${ref.read(supabaseClientProvider).auth.currentUser?.email ?? 'admin@camerahub.vn'}',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Header badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryTintOf(context),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.primaryTintOf(context),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.insights,
                          color: AppColors.primaryOf(context),
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'DỮ LIỆU THỜI GIAN THỰC • CAMERAHUB',
                          style: TextStyle(
                            color: AppColors.primaryDarkOf(context),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // KPI Grid (Responsive 4 cards or 2x2)
                  if (Responsive.isWide(context)) ...[
                    Row(
                      children: [
                        Expanded(
                          child: _buildMetricCard(
                            context,
                            title: 'Tổng thành viên',
                            value: '$totalUsers',
                            subtitle: 'Đã xác thực email',
                            icon: Icons.people_outline,
                            color: AppColors.primaryOf(context),
                            bgColor: AppColors.primaryTintOf(context),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildMetricCard(
                            context,
                            title: 'Tổng bài đăng',
                            value: '$totalProducts',
                            subtitle:
                                '$activeProducts đang bán · $soldProducts đã bán',
                            icon: Icons.inventory_2_outlined,
                            color: AppColors.primaryOf(context),
                            bgColor: AppColors.primaryTintOf(context),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildMetricCard(
                            context,
                            title: 'Báo cáo vi phạm',
                            value: '$pendingReports',
                            subtitle: pendingReports > 0
                                ? 'Cần xử lý ngay'
                                : 'Đã sạch sẽ',
                            icon: Icons.flag_outlined,
                            color: pendingReports > 0
                                ? AppColors.errorOf(context)
                                : AppColors.successOf(context),
                            bgColor: pendingReports > 0
                                ? AppColors.errorBgOf(context)
                                : AppColors.successBgOf(context),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildMetricCard(
                            context,
                            title: 'Tài khoản bị khóa',
                            value: '$bannedUsers',
                            subtitle: 'Vi phạm quy chế',
                            icon: Icons.block_flipped,
                            color: AppColors.warningOf(context),
                            bgColor: AppColors.warningBgOf(context),
                          ),
                        ),
                      ],
                    ),
                  ] else ...[
                    Row(
                      children: [
                        Expanded(
                          child: _buildMetricCard(
                            context,
                            title: 'Tổng thành viên',
                            value: '$totalUsers',
                            subtitle: 'Đã xác thực email',
                            icon: Icons.people_outline,
                            color: AppColors.primaryOf(context),
                            bgColor: AppColors.primaryTintOf(context),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildMetricCard(
                            context,
                            title: 'Tổng bài đăng',
                            value: '$totalProducts',
                            subtitle:
                                '$activeProducts đang bán · $soldProducts đã bán',
                            icon: Icons.inventory_2_outlined,
                            color: AppColors.primaryOf(context),
                            bgColor: AppColors.primaryTintOf(context),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildMetricCard(
                            context,
                            title: 'Báo cáo vi phạm',
                            value: '$pendingReports',
                            subtitle: pendingReports > 0
                                ? 'Cần xử lý ngay'
                                : 'Đã sạch sẽ',
                            icon: Icons.flag_outlined,
                            color: pendingReports > 0
                                ? AppColors.errorOf(context)
                                : AppColors.successOf(context),
                            bgColor: pendingReports > 0
                                ? AppColors.errorBgOf(context)
                                : AppColors.successBgOf(context),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildMetricCard(
                            context,
                            title: 'Tài khoản bị khóa',
                            value: '$bannedUsers',
                            subtitle: 'Vi phạm quy chế',
                            icon: Icons.block_flipped,
                            color: AppColors.warningOf(context),
                            bgColor: AppColors.warningBgOf(context),
                          ),
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 24),

                  // Thống kê theo khu vực / đơn vị
                  Text(
                    'Thành viên theo Khu vực / Đơn vị',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimaryOf(context),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceOf(context),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.borderSubtleOf(context),
                        width: 1,
                      ),
                    ),
                    child: uniStats.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.all(20.0),
                            child: Center(
                              child: Text(
                                'Chưa có dữ liệu phân bố thành viên',
                                style: TextStyle(
                                  color: AppColors.textSecondaryOf(context),
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          )
                        : ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: uniStats.length,
                            separatorBuilder: (context, index) => Divider(
                              height: 1,
                              color: AppColors.borderSubtleOf(context),
                            ),
                            itemBuilder: (context, index) {
                              final item = uniStats[index];
                              final uniName =
                                  item['university'] ?? 'Chưa xác định';
                              final count = item['count'] ?? 0;

                              return ListTile(
                                dense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 4,
                                ),
                                leading: CircleAvatar(
                                  radius: 14,
                                  backgroundColor: AppColors.primaryTintOf(
                                    context,
                                  ),
                                  child: Text(
                                    '${index + 1}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primaryOf(context),
                                    ),
                                  ),
                                ),
                                title: Text(
                                  uniName,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimaryOf(context),
                                  ),
                                ),
                                trailing: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceOverlayOf(context),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '$count TV',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textSecondaryOf(context),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(
            color: AppColors.primary,
            strokeWidth: 2,
          ),
        ),
        error: (err, _) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.65,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: const BoxDecoration(
                        color: AppColors.errorBg,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.error_outline,
                        size: 36,
                        color: AppColors.error,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      ErrorFormatter.format(err),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: () => ref.invalidate(adminStatsProvider),
                      icon: const Icon(Icons.refresh, size: 16),
                      label: const Text('Thử lại'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMetricCard(
    BuildContext context, {
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderSubtleOf(context), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondaryOf(context),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 16),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimaryOf(context),
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 11,
              color: AppColors.textMutedOf(context),
            ),
          ),
        ],
      ),
    );
  }
}

// ----------------------------------------------------
// TAB 2: BÁO CÁO VI PHẠM (REPORTS QUEUE)
// ----------------------------------------------------
class _ReportsTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportsAsync = ref.watch(adminReportsProvider);

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(adminReportsProvider);
      },
      child: reportsAsync.when(
        data: (reports) {
          if (reports.isEmpty) {
            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.65,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.successBgOf(context),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.check_circle_outline,
                            size: 40,
                            color: AppColors.successOf(context),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Hệ thống an toàn & sạch sẽ',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimaryOf(context),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Hiện không có tin đăng nào bị báo cáo vi phạm.',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondaryOf(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }

          return ResponsiveCenterBox(
            maxWidth: 1100,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: reports.length,
              itemBuilder: (context, index) {
                final report = reports[index];
                final product = report.product;
                final seller = product?.seller;

                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceOf(context),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.errorBgOf(context),
                      width: 1.5,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header: Lý do vi phạm & ngày báo cáo
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.errorBgOf(context),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.warning_amber_rounded,
                                    color: AppColors.errorOf(context),
                                    size: 14,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    report.reason,
                                    style: TextStyle(
                                      color: AppColors.errorOf(context),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              Formatters.formatDateTime(report.createdAt),
                              style: TextStyle(
                                color: AppColors.textMutedOf(context),
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        // Chi tiết phản ánh (nếu có)
                        if (report.details != null &&
                            report.details!.isNotEmpty) ...[
                          Text(
                            'Mô tả từ người báo: "${report.details}"',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondaryOf(context),
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],

                        // Thông tin sản phẩm bị báo cáo
                        if (product != null)
                          InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      ProductDetailScreen(product: product),
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceOverlayOf(context),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: AppColors.borderSubtleOf(context),
                                ),
                              ),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(6),
                                    child: product.images.isNotEmpty
                                        ? CachedNetworkImage(
                                            imageUrl: product.images.first,
                                            width: 50,
                                            height: 50,
                                            fit: BoxFit.cover,
                                          )
                                        : Container(
                                            width: 50,
                                            height: 50,
                                            color: AppColors.surfaceOverlayOf(
                                              context,
                                            ),
                                            child: Icon(
                                              Icons.image,
                                              size: 24,
                                              color: AppColors.textMutedOf(
                                                context,
                                              ),
                                            ),
                                          ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          product.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.textPrimaryOf(
                                              context,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Người bán: ${seller?.fullName ?? "Thành viên"} (${seller?.studentId ?? "N/A"}) - ${seller?.university ?? ""}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: AppColors.textSecondaryOf(
                                              context,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    Icons.chevron_right,
                                    size: 18,
                                    color: AppColors.textMutedOf(context),
                                  ),
                                ],
                              ),
                            ),
                          ),

                        const SizedBox(height: 12),
                        Divider(
                          height: 1,
                          color: AppColors.borderSubtleOf(context),
                        ),
                        const SizedBox(height: 10),

                        // Action buttons: Bỏ qua / Gỡ bài / Khóa tài khoản
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(60, 32),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                              ),
                              onPressed: () async {
                                try {
                                  await ref
                                      .read(adminControllerProvider)
                                      .resolveReport(report.id, 'dismissed');
                                  ref.invalidate(adminReportsProvider);
                                  ref.invalidate(adminStatsProvider);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Đã bỏ qua báo cáo!'),
                                        backgroundColor: AppColors.success,
                                      ),
                                    );
                                  }
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(ErrorFormatter.format(e)),
                                        backgroundColor: AppColors.error,
                                      ),
                                    );
                                  }
                                }
                              },
                              child: const Text(
                                'Bỏ qua',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                            if (report.productId.isNotEmpty) ...[
                              const SizedBox(width: 8),
                              FilledButton.icon(
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.errorBgOf(context),
                                  foregroundColor: AppColors.errorOf(context),
                                  minimumSize: const Size(80, 32),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                ),
                                icon: const Icon(Icons.delete_outline, size: 14),
                                label: const Text(
                                  'Gỡ bài',
                                  style: TextStyle(fontSize: 12),
                                ),
                                onPressed: () async {
                                  try {
                                    await ref
                                        .read(adminControllerProvider)
                                        .deleteProductAsAdmin(
                                          report.productId,
                                          reportId: report.id,
                                        );
                                    ref.invalidate(adminReportsProvider);
                                    ref.invalidate(adminStatsProvider);
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Đã gỡ bài đăng vi phạm!',
                                          ),
                                          backgroundColor: AppColors.success,
                                        ),
                                      );
                                    }
                                  } catch (e) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(ErrorFormatter.format(e)),
                                          backgroundColor: AppColors.error,
                                        ),
                                      );
                                    }
                                  }
                                },
                              ),
                            ],
                            if (seller != null) ...[
                              const SizedBox(width: 8),
                              FilledButton.icon(
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.error,
                                  foregroundColor: Colors.white,
                                  minimumSize: const Size(90, 32),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                ),
                                icon: const Icon(Icons.block, size: 14),
                                label: const Text(
                                  'Khóa TK',
                                  style: TextStyle(fontSize: 12),
                                ),
                                onPressed: () => _showBanDialog(
                                  context,
                                  ref,
                                  seller,
                                  report.id,
                                  report.productId,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(
            color: AppColors.primary,
            strokeWidth: 2,
          ),
        ),
        error: (err, _) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.65,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: const BoxDecoration(
                        color: AppColors.errorBg,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.error_outline,
                        size: 36,
                        color: AppColors.error,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      ErrorFormatter.format(err),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: () => ref.invalidate(adminStatsProvider),
                      icon: const Icon(Icons.refresh, size: 16),
                      label: const Text('Thử lại'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showBanDialog(
    BuildContext context,
    WidgetRef ref,
    UserProfile seller,
    String reportId,
    String productId,
  ) {
    final reasonController = TextEditingController(
      text: 'Vi phạm nghiêm trọng quy chế giao dịch CameraHub',
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceOf(context),
        title: Row(
          children: [
            Icon(Icons.block, color: AppColors.errorOf(context), size: 20),
            const SizedBox(width: 8),
            Text(
              'Khóa tài khoản ${seller.fullName}',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimaryOf(context),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Mã định danh: ${seller.studentId ?? "N/A"} - ${seller.university}',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondaryOf(context),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: reasonController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Lý do khóa tài khoản *',
              ),
            ),
          ],
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await ref
                    .read(adminControllerProvider)
                    .banUser(
                      seller.id,
                      reasonController.text,
                      reportId: reportId,
                    );
                // Gỡ luôn bài đăng
                await ref
                    .read(adminControllerProvider)
                    .deleteProductAsAdmin(productId);

                ref.invalidate(adminReportsProvider);
                ref.invalidate(adminStatsProvider);
                ref.invalidate(adminUsersProvider);

                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Đã khóa tài khoản ${seller.fullName} và gỡ bài viết!',
                      ),
                      backgroundColor: AppColors.success,
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(ErrorFormatter.format(e)),
                      backgroundColor: AppColors.error,
                    ),
                  );
                }
              }
            },
            child: const Text('Xác nhận khóa'),
          ),
        ],
      ),
    );
  }
}

// ----------------------------------------------------
// TAB 3: QUẢN LÝ SINH VIÊN (USERS MANAGEMENT)
// ----------------------------------------------------
class _UsersTab extends ConsumerWidget {
  final TextEditingController searchController;
  final bool onlyBanned;
  final Function(bool) onToggleBanned;

  const _UsersTab({
    required this.searchController,
    required this.onlyBanned,
    required this.onToggleBanned,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usersAsync = ref.watch(adminUsersProvider);

    return ResponsiveCenterBox(
      maxWidth: 1100,
      child: Column(
        children: [
          // Search & Filter header
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceOf(context),
              border: Border(
                bottom: BorderSide(
                  color: AppColors.borderSubtleOf(context),
                  width: 1,
                ),
              ),
            ),
            child: Column(
              children: [
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: searchController,
                  builder: (context, value, _) {
                    return TextField(
                      controller: searchController,
                      decoration: InputDecoration(
                        hintText: 'Tìm theo Mã định danh, Họ tên hoặc Khu vực...',
                        prefixIcon: const Icon(Icons.search, size: 20),
                        suffixIcon: value.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 18),
                                onPressed: () => searchController.clear(),
                              )
                            : null,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    FilterChip(
                      label: const Text('Tất cả'),
                      selected: !onlyBanned,
                      selectedColor: AppColors.primaryTintOf(context),
                      labelStyle: TextStyle(
                        color: !onlyBanned
                            ? AppColors.primaryOf(context)
                            : AppColors.textSecondaryOf(context),
                        fontWeight: !onlyBanned
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                      onSelected: (_) => onToggleBanned(false),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: const Text('Đã bị khóa'),
                      selected: onlyBanned,
                      selectedColor: AppColors.errorBgOf(context),
                      labelStyle: TextStyle(
                        color: onlyBanned
                            ? AppColors.errorOf(context)
                            : AppColors.textSecondaryOf(context),
                        fontWeight: onlyBanned
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                      onSelected: (_) => onToggleBanned(true),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // User list
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(adminUsersProvider);
              },
              child: ValueListenableBuilder<TextEditingValue>(
                valueListenable: searchController,
                builder: (context, searchVal, _) {
                  return usersAsync.when(
                    data: (users) {
                      var list = users;
                      if (onlyBanned) {
                        list = list.where((u) => u.isBanned).toList();
                      }
                      if (searchVal.text.trim().isNotEmpty) {
                        final q = searchVal.text.trim().toLowerCase();
                        list = list.where((u) {
                          return u.fullName.toLowerCase().contains(q) ||
                              (u.studentId?.toLowerCase().contains(q) ??
                                  false) ||
                              u.university.toLowerCase().contains(q);
                        }).toList();
                      }

                      if (list.isEmpty) {
                        return SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: SizedBox(
                            height: MediaQuery.of(context).size.height * 0.5,
                            child: Center(
                              child: Text(
                                'Không tìm thấy thành viên phù hợp',
                                style: TextStyle(
                                  color: AppColors.textSecondaryOf(context),
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ),
                        );
                      }

                      return ListView.separated(
                        padding: const EdgeInsets.all(12),
                        itemCount: list.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final user = list[index];

                          return Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceOf(context),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: user.isBanned
                                    ? AppColors.errorBgOf(context)
                                    : AppColors.borderSubtleOf(context),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 20,
                                  backgroundColor: user.isBanned
                                      ? AppColors.errorBgOf(context)
                                      : AppColors.primaryTintOf(context),
                                  child: Icon(
                                    user.isBanned
                                        ? Icons.block
                                        : (user.isAdmin
                                              ? Icons.admin_panel_settings
                                              : Icons.person_outline),
                                    color: user.isBanned
                                        ? AppColors.errorOf(context)
                                        : AppColors.primaryOf(context),
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              user.fullName,
                                              style: TextStyle(
                                                fontWeight: FontWeight.w700,
                                                fontSize: 14,
                                                color: AppColors.textPrimaryOf(
                                                  context,
                                                ),
                                              ),
                                            ),
                                          ),
                                          if (user.isAdmin)
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 6,
                                                    vertical: 2,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: AppColors.primaryTintOf(
                                                  context,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                              ),
                                              child: Text(
                                                'ADMIN',
                                                style: TextStyle(
                                                  fontSize: 9,
                                                  fontWeight: FontWeight.w800,
                                                  color:
                                                      AppColors.primaryDarkOf(
                                                        context,
                                                      ),
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Mã: ${user.studentId ?? "N/A"} · ${user.university}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textSecondaryOf(
                                            context,
                                          ),
                                        ),
                                      ),
                                      if (user.isBanned &&
                                          user.bannedReason != null)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            top: 4.0,
                                          ),
                                          child: Text(
                                            'Lý do khóa: ${user.bannedReason}',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: AppColors.errorOf(context),
                                              fontStyle: FontStyle.italic,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),

                                // Nút Nhắn tin & Khóa / Mở khóa
                                if (!user.isAdmin) ...[
                                  IconButton(
                                    tooltip: 'Nhắn tin cho khách hàng',
                                    icon: Icon(
                                      Icons.chat_bubble_outline,
                                      size: 20,
                                      color: AppColors.primaryOf(context),
                                    ),
                                    onPressed: () async {
                                      try {
                                        final roomId = await ref
                                            .read(chatControllerProvider)
                                            .getOrCreateSupportChatRoom(
                                              targetUserId: user.id,
                                            );
                                        if (!context.mounted) return;
                                        await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => ChatDetailScreen(
                                              roomId: roomId,
                                              otherUser: user,
                                            ),
                                          ),
                                        );
                                        ref.invalidate(chatRoomsProvider);
                                      } catch (e) {
                                        if (!context.mounted) return;
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              ErrorFormatter.format(e),
                                            ),
                                            backgroundColor: AppColors.error,
                                          ),
                                        );
                                      }
                                    },
                                  ),
                                  user.isBanned
                                      ? OutlinedButton(
                                          style: OutlinedButton.styleFrom(
                                            minimumSize: const Size(60, 32),
                                            side: BorderSide(
                                              color: AppColors.successOf(
                                                context,
                                              ),
                                            ),
                                          ),
                                          onPressed: () async {
                                            try {
                                              await ref
                                                  .read(adminControllerProvider)
                                                  .unbanUser(user.id);
                                              ref.invalidate(
                                                adminUsersProvider,
                                              );
                                              ref.invalidate(
                                                adminStatsProvider,
                                              );
                                              if (context.mounted) {
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                      'Đã mở khóa tài khoản cho ${user.fullName}!',
                                                    ),
                                                    backgroundColor:
                                                        AppColors.success,
                                                  ),
                                                );
                                              }
                                            } catch (e) {
                                              if (context.mounted) {
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                      ErrorFormatter.format(e),
                                                    ),
                                                    backgroundColor:
                                                        AppColors.error,
                                                  ),
                                                );
                                              }
                                            }
                                          },
                                          child: Text(
                                            'Mở khóa',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: AppColors.successOf(
                                                context,
                                              ),
                                            ),
                                          ),
                                        )
                                      : OutlinedButton(
                                          style: OutlinedButton.styleFrom(
                                            minimumSize: const Size(60, 32),
                                            backgroundColor:
                                                AppColors.errorBgOf(context),
                                            side: BorderSide(
                                              color: AppColors.errorBgOf(
                                                context,
                                              ),
                                            ),
                                          ),
                                          onPressed: () => _showUserBanDialog(
                                            context,
                                            ref,
                                            user,
                                          ),
                                          child: Text(
                                            'Khóa',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: AppColors.errorOf(context),
                                            ),
                                          ),
                                        ),
                                ],
                              ],
                            ),
                          );
                        },
                      );
                    },
                    loading: () => const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                        strokeWidth: 2,
                      ),
                    ),
                    error: (err, _) => SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: SizedBox(
                        height: MediaQuery.of(context).size.height * 0.65,
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: const BoxDecoration(
                                    color: AppColors.errorBg,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.error_outline,
                                    size: 36,
                                    color: AppColors.error,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  ErrorFormatter.format(err),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                OutlinedButton.icon(
                                  onPressed: () =>
                                      ref.invalidate(adminUsersProvider),
                                  icon: const Icon(Icons.refresh, size: 16),
                                  label: const Text('Thử lại'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showUserBanDialog(
    BuildContext context,
    WidgetRef ref,
    UserProfile user,
  ) {
    final reasonController = TextEditingController(
      text: 'Vi phạm quy chế trao đổi mua bán CameraHub',
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceOf(context),
        title: Row(
          children: [
            Icon(Icons.block, color: AppColors.errorOf(context), size: 20),
            const SizedBox(width: 8),
            Text(
              'Khóa tài khoản ${user.fullName}',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimaryOf(context),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: reasonController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Lý do khóa tài khoản *',
              ),
            ),
          ],
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await ref
                    .read(adminControllerProvider)
                    .banUser(user.id, reasonController.text);
                ref.invalidate(adminUsersProvider);
                ref.invalidate(adminStatsProvider);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Đã khóa tài khoản ${user.fullName}!'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(ErrorFormatter.format(e)),
                      backgroundColor: AppColors.error,
                    ),
                  );
                }
              }
            },
            child: const Text('Khóa tài khoản'),
          ),
        ],
      ),
    );
  }
}

// ----------------------------------------------------
// TAB 4: DUYỆT THẺ SINH VIÊN (STUDENT VERIFICATIONS)
// ----------------------------------------------------
class _VerificationsTab extends ConsumerWidget {
  const _VerificationsTab();

  void _showCardPreviewDialog(
    BuildContext context, {
    required String path,
    required UserProfile student,
  }) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Xác minh: ${student.fullName}'),
        content: SizedBox(
          width: 600,
          child: InteractiveViewer(
            minScale: 0.5,
            maxScale: 4,
            child: StudentCardPreview(
              path: path,
              ownerId: student.id,
              height: MediaQuery.sizeOf(dialogContext).height * 0.55,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  void _showRejectDialog(
    BuildContext context,
    WidgetRef ref,
    UserProfile user,
  ) {
    final reasonController = TextEditingController(
      text: 'Ảnh giấy tờ xác minh chưa rõ nét hoặc không khớp thông tin tài khoản',
    );
    const quickReasons = [
      'Ảnh thẻ bị mờ / chói sáng',
      'Thông tin trên giấy tờ không khớp hồ sơ',
      'Ảnh giấy tờ xác minh không hợp lệ hoặc bị che khuất',
    ];

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceOf(context),
        title: Row(
          children: [
            Icon(Icons.cancel_outlined,
                color: AppColors.errorOf(context), size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Từ chối xác minh ${user.fullName}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimaryOf(context),
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: quickReasons.map((reason) {
                return ActionChip(
                  label: Text(reason, style: const TextStyle(fontSize: 11)),
                  onPressed: () => reasonController.text = reason,
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: reasonController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Lý do từ chối *',
              ),
            ),
          ],
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () async {
              final reason = reasonController.text;
              Navigator.pop(ctx);
              try {
                await ref
                    .read(adminControllerProvider)
                    .rejectStudentVerification(user.id, reason);
                ref.invalidate(adminPendingVerificationsProvider);
                ref.invalidate(adminUsersProvider);
                ref.invalidate(adminStatsProvider);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Đã từ chối yêu cầu xác minh của ${user.fullName}.',
                      ),
                      backgroundColor: AppColors.warning,
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(ErrorFormatter.format(e)),
                      backgroundColor: AppColors.error,
                    ),
                  );
                }
              }
            },
            child: const Text('Xác nhận từ chối'),
          ),
        ],
      ),
    ).then((_) => reasonController.dispose());
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pendingAsync = ref.watch(adminPendingVerificationsProvider);

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(adminPendingVerificationsProvider);
        ref.invalidate(adminStatsProvider);
      },
      child: pendingAsync.when(
        data: (users) {
          if (users.isEmpty) {
            return ResponsiveCenterBox(
              maxWidth: 900,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: SizedBox(
                  height: MediaQuery.of(context).size.height * 0.65,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: AppColors.successBgOf(context),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.verified_user_rounded,
                              size: 44,
                              color: AppColors.successOf(context),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Không có yêu cầu duyệt thẻ nào!',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimaryOf(context),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Tất cả ảnh xác minh gửi lên đều đã được xử lý.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondaryOf(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }

          return ResponsiveCenterBox(
            maxWidth: 960,
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: users.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final student = users[index];
                final cardUrl = student.studentCardUrl;

                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceOf(context),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.borderOf(context),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 22,
                            backgroundColor: AppColors.primaryTintOf(context),
                            child: Icon(
                              Icons.badge_outlined,
                              color: AppColors.primaryOf(context),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  student.fullName,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimaryOf(context),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Mã: ${student.studentId ?? 'Chưa cập nhật'} • ${student.university.isNotEmpty ? student.university : 'CameraHub'}',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: AppColors.textSecondaryOf(context),
                                  ),
                                ),
                                if (student.phone != null &&
                                    student.phone!.trim().isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    'SĐT: ${student.phone}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textMutedOf(context),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.warningBgOf(context),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Chờ duyệt',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.warningOf(context),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (cardUrl != null &&
                          StudentCardStorage.isCardPath(
                            cardUrl,
                            ownerId: student.id,
                          ))
                        OutlinedButton.icon(
                          onPressed: () => _showCardPreviewDialog(
                            context,
                            path: cardUrl,
                            student: student,
                          ),
                          icon: const Icon(Icons.zoom_in),
                          label: const Text('Xem ảnh xác minh'),
                        )
                      else
                        const Text(
                          'Không có ảnh xác minh riêng tư. Yêu cầu thành viên gửi lại ảnh.',
                        ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () =>
                                  _showRejectDialog(context, ref, student),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.errorOf(context),
                                side: BorderSide(
                                  color: AppColors.errorOf(context),
                                ),
                                minimumSize: const Size(0, 44),
                              ),
                              icon: const Icon(Icons.close, size: 16),
                              label: const Text('Từ chối'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: () async {
                                try {
                                  await ref
                                      .read(adminControllerProvider)
                                      .approveStudentVerification(student.id);
                                  ref.invalidate(
                                    adminPendingVerificationsProvider,
                                  );
                                  ref.invalidate(adminUsersProvider);
                                  ref.invalidate(adminStatsProvider);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Đã duyệt tích xanh cho ${student.fullName}!',
                                        ),
                                        backgroundColor: AppColors.success,
                                      ),
                                    );
                                  }
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(ErrorFormatter.format(e)),
                                        backgroundColor: AppColors.error,
                                      ),
                                    );
                                  }
                                }
                              },
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.success,
                                minimumSize: const Size(0, 44),
                              ),
                              icon: const Icon(Icons.verified, size: 16),
                              label: const Text('Duyệt tích xanh'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.6,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline,
                        size: 36, color: AppColors.error),
                    const SizedBox(height: 12),
                    Text(
                      ErrorFormatter.format(err),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: () =>
                          ref.invalidate(adminPendingVerificationsProvider),
                      icon: const Icon(Icons.refresh, size: 16),
                      label: const Text('Thử lại'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
