import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/error_formatter.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../auth/controllers/auth_controller.dart';
import '../controllers/chat_controller.dart';
import 'chat_detail_screen.dart';

class ChatListScreen extends ConsumerWidget {
  final bool showAppBar;
  const ChatListScreen({super.key, this.showAppBar = true});

  Future<void> _openAdminSupportChat(
    BuildContext context,
    WidgetRef ref,
  ) async {
    try {
      final roomId =
          await ref.read(chatControllerProvider).getOrCreateSupportChatRoom();
      if (!context.mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ChatDetailScreen(roomId: roomId),
        ),
      );
      ref.invalidate(chatRoomsProvider);
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ErrorFormatter.format(e)),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chatRoomsAsync = ref.watch(chatRoomsProvider);
    final isAdmin = ref.watch(currentProfileProvider).value?.isAdmin == true;

    return Scaffold(
      appBar: showAppBar
          ? AppBar(
              title: const Text('Tin nhắn & Hỗ trợ'),
              actions: [
                if (!isAdmin)
                  TextButton.icon(
                    onPressed: () => _openAdminSupportChat(context, ref),
                    icon: const Icon(Icons.support_agent, size: 18),
                    label: const Text('Chat Admin'),
                  ),
              ],
            )
          : null,
      body: ResponsiveCenterBox(
        maxWidth: 800,
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(chatRoomsProvider);
          },
        child: chatRoomsAsync.when(
          data: (rooms) {
            if (rooms.isEmpty) {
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
                              color: AppColors.surfaceOverlayOf(context),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.mark_chat_unread_outlined,
                                size: 40, color: AppColors.textMutedOf(context)),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Chưa có cuộc trò chuyện nào',
                            style: TextStyle(
                              fontSize: 15,
                              color: AppColors.textPrimaryOf(context),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isAdmin
                                ? 'Tin nhắn từ khách hàng sẽ hiển thị tại đây.'
                                : 'Nhắn tin trực tiếp với Quản trị viên CameraHub để được tư vấn và hỗ trợ!',
                            style: TextStyle(
                                fontSize: 13, color: AppColors.textSecondaryOf(context)),
                            textAlign: TextAlign.center,
                          ),
                          if (!isAdmin) ...[
                            const SizedBox(height: 16),
                            FilledButton.icon(
                              onPressed: () =>
                                  _openAdminSupportChat(context, ref),
                              icon: const Icon(Icons.support_agent, size: 18),
                              label: const Text('Chat với Quản trị viên'),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }

            return ListView.separated(
              itemCount: rooms.length,
              separatorBuilder: (context, index) => Divider(height: 1, color: AppColors.borderSubtleOf(context)),
              itemBuilder: (context, index) {
                final room = rooms[index];
                final otherUser = room.otherUser;
                final product = room.product;
                final isUserOnline = otherUser?.isOnline == true;

                return ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: Stack(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor:
                            AppColors.primary.withValues(alpha: 0.15),
                        child: const Icon(Icons.person,
                            color: AppColors.primary, size: 28),
                      ),
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isUserOnline
                                ? const Color(0xFF10B981)
                                : const Color(0xFF9CA3AF),
                            border: Border.all(
                              color: Theme.of(context).scaffoldBackgroundColor,
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                      if (product != null && product.images.isNotEmpty)
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: CachedNetworkImage(
                              imageUrl: product.images.first,
                              width: 22,
                              height: 22,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                    ],
                  ),
                  title: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          otherUser?.fullName ?? 'Khách hàng',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        Formatters.formatDateTime(room.updatedAt),
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (product != null)
                        Text(
                          'Sản phẩm: ${product.title}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.primaryDark,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        )
                      else
                        const Text(
                          'Tư vấn & Hỗ trợ CameraHub',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.primaryDark,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isUserOnline
                                  ? const Color(0xFF10B981)
                                  : const Color(0xFF9CA3AF),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              otherUser != null
                                  ? '${otherUser.onlineStatusText} • ${otherUser.university}'
                                  : 'CameraHub',
                              style: TextStyle(
                                fontSize: 11,
                                color: isUserOnline
                                    ? const Color(0xFF059669)
                                    : AppColors.textSecondary,
                                fontWeight: isUserOnline
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChatDetailScreen(
                          roomId: room.id,
                          product: product,
                          otherUser: otherUser,
                        ),
                      ),
                    ).then((_) {
                      ref.invalidate(chatRoomsProvider);
                    });
                  },
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: SizedBox(
              height: MediaQuery.of(context).size.height * 0.65,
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
                        onPressed: () => ref.invalidate(chatRoomsProvider),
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
      ),
    ),
  );
}
}
