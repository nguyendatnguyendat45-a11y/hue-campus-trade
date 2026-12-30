import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/auth/controllers/auth_controller.dart';
import 'image_compress_service.dart';

enum StudentCardImageType {
  jpeg('jpg', 'image/jpeg'),
  png('png', 'image/png'),
  webp('webp', 'image/webp');

  const StudentCardImageType(this.extension, this.contentType);

  final String extension;
  final String contentType;
}

class StudentCardStorage {
  StudentCardStorage(this._client);

  static const bucket = 'student-cards';
  static const maxBytes = 10 * 1024 * 1024;

  static final _pathPattern = RegExp(
    r'^[a-f0-9]{8}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{12}/card_[0-9]+_[a-f0-9]{16}\.(jpg|png|webp)$',
  );

  final SupabaseClient _client;

  static bool isCardPath(String? value, {required String ownerId}) =>
      value != null &&
      value.startsWith('$ownerId/') &&
      _pathPattern.stringMatch(value) == value;

  static StudentCardImageType? imageType(Uint8List bytes) {
    bool matches(int offset, List<int> signature) {
      if (bytes.length < offset + signature.length) return false;
      for (var i = 0; i < signature.length; i++) {
        if (bytes[offset + i] != signature[i]) return false;
      }
      return true;
    }

    if (matches(0, const [0xff, 0xd8, 0xff])) return StudentCardImageType.jpeg;
    if (matches(0, const [0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a])) {
      return StudentCardImageType.png;
    }
    if (matches(0, const [0x52, 0x49, 0x46, 0x46]) &&
        matches(8, const [0x57, 0x45, 0x42, 0x50])) {
      return StudentCardImageType.webp;
    }
    return null;
  }

  Future<void> submit(Uint8List bytes) async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw const AuthException('Vui lòng đăng nhập để gửi ảnh thẻ sinh viên.');
    }
    if (bytes.lengthInBytes > maxBytes || imageType(bytes) == null) {
      throw const FormatException('Chỉ dùng ảnh JPG, PNG hoặc WebP tối đa 10 MB.');
    }

    final upload = await ImageCompressService.compressImageBytes(bytes);
    final type = imageType(upload);
    if (type == null || upload.lengthInBytes > maxBytes) {
      throw const FormatException('Không thể chuẩn bị ảnh thẻ sinh viên.');
    }

    final random = Random.secure();
    final suffix = List.generate(
      8,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    final now = DateTime.now().microsecondsSinceEpoch;
    final path = '${user.id}/card_${now}_$suffix.${type.extension}';
    if (!isCardPath(path, ownerId: user.id)) {
      throw const FormatException('Không thể tạo đường dẫn ảnh thẻ sinh viên.');
    }

    final storage = _client.storage.from(bucket);
    await storage.uploadBinary(
      path,
      upload,
      fileOptions: FileOptions(cacheControl: '0', contentType: type.contentType),
    );
    try {
      await _client
          .from('profiles')
          .update({
            'student_card_url': path,
            'verification_status': 'pending',
            'verification_note': null,
          })
          .eq('id', user.id)
          .select('id')
          .single();
    } on PostgrestException {
      // The bucket permits deleting only unreferenced objects in our own folder.
      try {
        await storage.remove([path]);
      } catch (_) {
        // Keep the original database error.
      }
      rethrow;
    }
  }

  Future<Uint8List> download({required String path, required String ownerId}) {
    if (!isCardPath(path, ownerId: ownerId)) {
      throw const FormatException('Đường dẫn ảnh thẻ không hợp lệ.');
    }
    return _client.storage.from(bucket).download(path);
  }
}

final studentCardStorageProvider = Provider<StudentCardStorage>((ref) {
  return StudentCardStorage(ref.watch(supabaseClientProvider));
});

final _studentCardBytesProvider = FutureProvider.autoDispose
    .family<Uint8List, ({String path, String ownerId})>((ref, card) {
      if (ref.watch(currentUserIdProvider) == null) {
        throw const AuthException('Vui lòng đăng nhập để xem ảnh thẻ.');
      }
      return ref.watch(studentCardStorageProvider).download(
        path: card.path,
        ownerId: card.ownerId,
      );
    });

class StudentCardPreview extends ConsumerWidget {
  const StudentCardPreview({
    required this.path,
    required this.ownerId,
    required this.height,
    this.fit = BoxFit.contain,
    super.key,
  });

  final String path;
  final String ownerId;
  final double height;
  final BoxFit fit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const unavailable = Text('Không thể tải ảnh thẻ sinh viên.');
    final card = (path: path, ownerId: ownerId);
    return SizedBox(
      width: double.infinity,
      height: height,
      child: ref.watch(_studentCardBytesProvider(card)).when(
        skipLoadingOnReload: false,
        skipLoadingOnRefresh: false,
        data: (bytes) => Image.memory(
          bytes,
          fit: fit,
          errorBuilder: (context, error, stackTrace) =>
              const Center(child: unavailable),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => const Center(child: unavailable),
      ),
    );
  }
}
