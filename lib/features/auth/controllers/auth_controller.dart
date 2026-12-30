import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/constants/hue_universities.dart';
import '../../profile/models/user_profile.dart';

final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

final authStateProvider = StreamProvider<AuthState>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return client.auth.onAuthStateChange;
});

final currentUserIdProvider = Provider<String?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (state) => state.session?.user.id,
    loading: () => ref.watch(supabaseClientProvider).auth.currentUser?.id,
    error: (_, _) => ref.watch(supabaseClientProvider).auth.currentUser?.id,
  );
});

final currentProfileProvider = FutureProvider<UserProfile?>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return null;

  final client = ref.watch(supabaseClientProvider);
  final user = client.auth.currentUser;
  if (user == null || user.id != userId) return null;

  try {
    final response = await client
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    if (response != null) {
      // Cập nhật ngầm thời điểm truy cập mới nhất (Heartbeat)
      Future.microtask(() async {
        try {
          await client.from('profiles').update({
            'last_seen_at': DateTime.now().toUtc().toIso8601String(),
          }).eq('id', user.id);
        } catch (_) {}
      });

      return UserProfile.fromJson(response);
    }

    // Nếu profiles chưa có bản ghi, tạo từ user_metadata đã lưu lúc đăng ký
    final meta = user.userMetadata ?? {};
    final newProfile = {
      'id': user.id,
      'full_name': meta['full_name'] as String? ?? 'Sinh viên',
      'university': meta['university'] as String? ?? 'Đại học Huế',
      'student_id': meta['student_id'] as String?,
      'phone': meta['phone'] as String?,
      'rating_avg': 5.0,
    };

    await client.from('profiles').upsert(newProfile);
    return UserProfile.fromJson(newProfile);
  } catch (e) {
    return null;
  }
});

class SavedProductIdsNotifier extends Notifier<List<String>> {
  @override
  List<String> build() {
    final userId = ref.watch(currentUserIdProvider);
    if (userId == null) return const [];

    final client = ref.watch(supabaseClientProvider);
    final user = client.auth.currentUser;
    if (user == null || user.id != userId) return const [];

    // Đồng bộ từ bảng saved_products trong DB ở background
    Future.microtask(() => _fetchFromDatabase(userId));

    return const [];
  }

  Future<void> _fetchFromDatabase(String userId) async {
    try {
      final client = ref.read(supabaseClientProvider);
      final response = await client
          .from('saved_products')
          .select('product_id')
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      if (ref.read(currentUserIdProvider) != userId) return;

      final dbIds = (response as List)
          .map((e) => e['product_id']?.toString() ?? '')
          .where((id) => id.isNotEmpty)
          .toList();

      state = dbIds;
    } catch (_) {
      // Fallback an toàn nếu bảng chưa tạo trên Supabase
    }
  }

  Future<bool> toggle(String productId) async {
    final client = ref.read(supabaseClientProvider);
    final user = client.auth.currentUser;
    if (user == null) {
      throw const AuthException('Vui lòng đăng nhập để lưu tin đăng');
    }

    final previousState = List<String>.from(state);
    final current = List<String>.from(previousState);
    final bool isNowSaved;

    if (current.contains(productId)) {
      current.remove(productId);
      isNowSaved = false;
      state = current; // Phản hồi tức thì 0ms (Optimistic update)

      try {
        await client
            .from('saved_products')
            .delete()
            .match({'user_id': user.id, 'product_id': productId});
      } catch (_) {
        state = previousState;
        rethrow;
      }
    } else {
      current.insert(0, productId);
      isNowSaved = true;
      state = current; // Phản hồi tức thì 0ms (Optimistic update)

      try {
        await client.from('saved_products').insert({
          'user_id': user.id,
          'product_id': productId,
        });
      } catch (_) {
        state = previousState;
        rethrow;
      }
    }

    return isNowSaved;
  }
}

final savedProductIdsProvider =
    NotifierProvider<SavedProductIdsNotifier, List<String>>(SavedProductIdsNotifier.new);

class AuthController {
  final SupabaseClient _client;

  AuthController(this._client);

  Future<void> updateLastSeen() async {
    final user = _client.auth.currentUser;
    if (user == null) return;
    try {
      await _client.from('profiles').update({
        'last_seen_at': DateTime.now().toUtc().toIso8601String(),
      }).eq('id', user.id);
    } catch (_) {}
  }

  Future<String> resolveEmailFromIdentifier(String identifier) async {
    final email = identifier.trim().toLowerCase();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      throw const AuthException('Vui lòng nhập địa chỉ email hợp lệ.');
    }
    return email;
  }

  Future<void> signIn({
    String? email,
    String? identifier,
    required String password,
  }) async {
    final resolvedEmail = await resolveEmailFromIdentifier(identifier ?? email ?? '');

    final res = await _client.auth.signInWithPassword(
      email: resolvedEmail,
      password: password,
    );

    // Khi đăng nhập thành công, client chắc chắn đã có quyền authenticated
    final user = res.user;
    if (user != null) {
      try {
        final existing = await _client
            .from('profiles')
            .select()
            .eq('id', user.id)
            .maybeSingle();

        if (existing != null) {
          final isBanned = existing['is_banned'] as bool? ?? false;
          if (isBanned) {
            final reason = existing['banned_reason'] as String? ??
                'Vi phạm quy chế Đại học Huế';
            await _client.auth.signOut();
            throw AuthException(
              'Tài khoản của bạn đã bị khóa!\nLý do: $reason\nVui lòng liên hệ support@hueuni.edu.vn để giải trình.',
            );
          }
        } else {
          final meta = user.userMetadata ?? {};
          final rawStudentId = meta['student_id'] as String?;
          final savedStudentId = rawStudentId?.trim().toUpperCase();

          await _client.from('profiles').upsert({
            'id': user.id,
            'full_name': meta['full_name'] as String? ?? 'Sinh viên',
            'university': meta['university'] as String? ?? 'Đại học Huế',
            'student_id': savedStudentId,
            'phone': meta['phone'] as String?,
            'rating_avg': 5.0,
            'role': 'student',
            'is_banned': false,
          });
        }
      } catch (e) {
        if (e is AuthException) rethrow;
      }
    }
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String fullName,
    required String university,
    required String studentId,
    String? phone,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    if (!HueUniversity.isValidHueEmail(cleanEmail)) {
      throw const AuthException(
        'Vui lòng sử dụng email sinh viên thuộc hệ thống Đại học Huế để đăng ký!',
      );
    }

    // Luôn chuẩn hóa Mã số sinh viên thành VIẾT HOA khi lưu trữ
    final cleanStudentId = studentId.trim().toUpperCase();
    final res = await _client.auth.signUp(
      email: cleanEmail,
      password: password,
      data: {
        'full_name': fullName.trim(),
        'university': university.trim(),
        'student_id': cleanStudentId, // Luôn lưu VIẾT HOA
        'phone': phone?.trim(),
      },
    );

    final user = res.user;
    // Chỉ thực hiện upsert trực tiếp từ client nếu đã có session hợp lệ
    // (Nếu chưa có session do cần confirm email, profile sẽ tự động được tạo khi user đăng nhập lần đầu)
    if (user != null && _client.auth.currentSession != null) {
      try {
        await _client.from('profiles').update({
          'full_name': fullName.trim(),
          'university': university.trim(),
          'student_id': cleanStudentId,
          'phone': phone?.trim(),
        }).eq('id', user.id);
      } catch (_) {}
    }
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  Future<String> sendPasswordResetEmail(String identifier) async {
    final resolvedEmail = await resolveEmailFromIdentifier(identifier);
    await _client.auth.resetPasswordForEmail(resolvedEmail);
    return resolvedEmail;
  }

  Future<void> resetPasswordWithOtp({
    required String email,
    required String token,
    required String newPassword,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final cleanToken = token.trim();

    if (cleanToken.isEmpty) {
      throw const AuthException('Vui lòng nhập mã xác nhận (OTP)');
    }
    if (newPassword.length < 6) {
      throw const AuthException('Mật khẩu mới phải từ 6 ký tự trở lên');
    }

    // 1. Xác thực mã OTP phục hồi mật khẩu
    await _client.auth.verifyOTP(
      email: cleanEmail,
      token: cleanToken,
      type: OtpType.recovery,
    );

    // 2. Cập nhật mật khẩu mới cho người dùng
    await _client.auth.updateUser(
      UserAttributes(password: newPassword),
    );

    // 3. Đăng xuất phiên tạm để bắt buộc đăng nhập an toàn bằng mật khẩu mới
    await _client.auth.signOut();
  }

  Future<void> updateProfile({
    required String fullName,
    required String university,
    String? phone,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw const AuthException('Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại!');
    }

    final cleanName = fullName.trim();
    final cleanUni = university.trim();
    final cleanPhone = phone?.trim();

    await _client.from('profiles').update({
      'full_name': cleanName,
      'university': cleanUni,
      'phone': (cleanPhone != null && cleanPhone.isNotEmpty) ? cleanPhone : null,
    }).eq('id', user.id);

    await _client.auth.updateUser(
      UserAttributes(
        data: {
          'full_name': cleanName,
          'university': cleanUni,
          'phone': (cleanPhone != null && cleanPhone.isNotEmpty) ? cleanPhone : null,
        },
      ),
    );
  }

  Future<void> changePassword({required String newPassword}) async {
    if (newPassword.length < 6) {
      throw const AuthException('Mật khẩu mới phải từ 6 ký tự trở lên');
    }
    await _client.auth.updateUser(
      UserAttributes(password: newPassword),
    );
  }
}

final authControllerProvider = Provider<AuthController>((ref) {
  return AuthController(ref.watch(supabaseClientProvider));
});
