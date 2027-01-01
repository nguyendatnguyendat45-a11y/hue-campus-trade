import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/services/image_compress_service.dart';
import '../../auth/controllers/auth_controller.dart';
import '../models/chat_room_model.dart';
import '../models/message_model.dart';

final chatRoomsProvider = FutureProvider<List<ChatRoomModel>>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return [];

  final client = ref.watch(supabaseClientProvider);
  final profile = ref.watch(currentProfileProvider).value;
  final isAdmin = profile?.isAdmin == true;

  var query = client
      .from('chat_rooms')
      .select('*, products(*), buyer:chat_buyer(*), seller:chat_seller(*)');

  if (!isAdmin) {
    query = query.or('buyer_id.eq.$userId,seller_id.eq.$userId');
  }

  final response = await query.order('updated_at', ascending: false);

  return (response as List)
      .map((e) => ChatRoomModel.fromJson(e as Map<String, dynamic>, userId))
      .toList();
});

final messagesStreamProvider =
    StreamProvider.family<List<MessageModel>, String>((ref, roomId) {
  final client = ref.watch(supabaseClientProvider);

  return client
      .from('messages')
      .stream(primaryKey: ['id'])
      .eq('room_id', roomId)
      .order('created_at', ascending: true)
      .map((rows) => rows.map((e) => MessageModel.fromJson(e)).toList());
});

class ChatController {
  final SupabaseClient _client;

  ChatController(this._client);

  Future<String> getOrCreateChatRoom({
    required String productId,
    required String sellerId,
  }) async {
    final currentUser = _client.auth.currentUser;
    if (currentUser == null) throw Exception('Vui lòng đăng nhập để nhắn tin');

    if (currentUser.id == sellerId) {
      throw Exception('Bạn không thể tự nhắn tin cho sản phẩm của chính mình');
    }

    Future<Map<String, dynamic>?> findRoom() => _client
        .from('chat_rooms')
        .select('id')
        .eq('product_id', productId)
        .eq('buyer_id', currentUser.id)
        .maybeSingle();

    final existingRoom = await findRoom();
    if (existingRoom != null) return existingRoom['id'] as String;

    try {
      final newRoom = await _client
          .from('chat_rooms')
          .insert({
            'product_id': productId,
            'buyer_id': currentUser.id,
            'seller_id': sellerId,
          })
          .select('id')
          .single();
      return newRoom['id'] as String;
    } on PostgrestException catch (error) {
      if (error.code != '23505') rethrow;

      // Another request may have created the unique buyer/product room.
      final concurrentRoom = await findRoom();
      if (concurrentRoom == null) rethrow;
      return concurrentRoom['id'] as String;
    }
  }

  Future<String> getOrCreateSupportChatRoom({String? targetUserId}) async {
    final currentUser = _client.auth.currentUser;
    if (currentUser == null) throw Exception('Vui lòng đăng nhập để nhắn tin');

    try {
      final res = await _client.rpc(
        'get_or_create_support_chat_room',
        params: {'p_target_user_id': targetUserId},
      );
      if (res is String && res.isNotEmpty) {
        return res;
      }
    } catch (_) {
      // Fallback nếu DB chưa chạy docs/admin_chat_setup.sql
    }

    final String buyerId;
    final String sellerId;
    if (targetUserId != null && targetUserId.isNotEmpty) {
      buyerId = targetUserId;
      sellerId = currentUser.id;
    } else {
      buyerId = currentUser.id;
      final adminRow = await _client
          .from('profiles')
          .select('id')
          .eq('role', 'admin')
          .order('created_at', ascending: true)
          .limit(1)
          .maybeSingle();
      if (adminRow == null) {
        throw Exception('Chưa có tài khoản Quản trị viên trong hệ thống');
      }
      sellerId = adminRow['id'] as String;
    }

    if (buyerId == sellerId) {
      throw Exception('Không thể tự nhắn tin với chính mình');
    }

    final existing = await _client
        .from('chat_rooms')
        .select('id')
        .isFilter('product_id', null)
        .eq('buyer_id', buyerId)
        .eq('seller_id', sellerId)
        .maybeSingle();
    if (existing != null) return existing['id'] as String;

    final inserted = await _client
        .from('chat_rooms')
        .insert({
          'product_id': null,
          'buyer_id': buyerId,
          'seller_id': sellerId,
        })
        .select('id')
        .single();
    return inserted['id'] as String;
  }

  Future<void> sendMessage({
    required String roomId,
    required String content,
  }) async {
    final currentUser = _client.auth.currentUser;
    if (currentUser == null) throw Exception('Vui lòng đăng nhập');
    if (content.trim().isEmpty) return;

    await _client.from('messages').insert({
      'room_id': roomId,
      'sender_id': currentUser.id,
      'content': content.trim(),
    });
  }

  Future<void> sendImageMessage({
    required String roomId,
    required Uint8List bytes,
    required String originalFileName,
  }) async {
    final currentUser = _client.auth.currentUser;
    if (currentUser == null) throw Exception('Vui lòng đăng nhập');

    // Nén ảnh qua ImageCompressService trước khi upload
    final uploadBytes = await ImageCompressService.compressImageBytes(bytes);

    final safeTimestamp = DateTime.now().millisecondsSinceEpoch;
    final filePath = 'chat/${currentUser.id}_$safeTimestamp.jpg';

    await _client.storage.from('product-images').uploadBinary(
          filePath,
          uploadBytes,
          fileOptions: const FileOptions(
            contentType: 'image/jpeg',
            cacheControl: '3600',
            upsert: true,
          ),
        );

    final imageUrl =
        _client.storage.from('product-images').getPublicUrl(filePath);
    await sendMessage(roomId: roomId, content: '[IMAGE]:$imageUrl');
  }

  Future<void> sendLocationMeetingMessage({
    required String roomId,
    required String spotName,
    required String address,
  }) async {
    final content = '[LOCATION]:$spotName - $address';
    await sendMessage(roomId: roomId, content: content);
  }

  Future<void> sendAppointmentMessage({
    required String roomId,
    required String spotName,
    required String timeText,
    double? latitude,
    double? longitude,
  }) async {
    final buffer = StringBuffer('[APPOINTMENT]:spot:$spotName|time:$timeText');
    if (latitude != null && longitude != null) {
      buffer.write('|lat:$latitude|lng:$longitude');
    }
    await sendMessage(roomId: roomId, content: buffer.toString());
  }
}

final chatControllerProvider = Provider<ChatController>((ref) {
  return ChatController(ref.watch(supabaseClientProvider));
});
