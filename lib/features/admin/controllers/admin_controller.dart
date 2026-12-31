import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../profile/models/user_profile.dart';
import '../models/report_model.dart';

final adminControllerProvider = Provider<AdminController>((ref) {
  return AdminController(ref.watch(supabaseClientProvider));
});

final adminStatsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return {};
  final controller = ref.watch(adminControllerProvider);
  return controller.getStats();
});

final adminReportsProvider = FutureProvider<List<ReportModel>>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return [];
  final controller = ref.watch(adminControllerProvider);
  return controller.getReports();
});

final adminUsersProvider = FutureProvider<List<UserProfile>>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return [];
  final controller = ref.watch(adminControllerProvider);
  return controller.getAllUsers();
});

final adminPendingVerificationsProvider =
    FutureProvider<List<UserProfile>>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return [];
  final controller = ref.watch(adminControllerProvider);
  return controller.getPendingVerifications();
});

class AdminController {
  final SupabaseClient _client;

  AdminController(this._client);

  Future<Map<String, dynamic>> getStats() async {
    try {
      final res = await _client.rpc('get_admin_stats');
      if (res is Map) {
        return Map<String, dynamic>.from(res);
      }
    } catch (_) {
      // Fallback khi RPC get_admin_stats chưa được cài đặt hoặc bị lỗi trên DB
    }

    Future<List<Map<String, dynamic>>> safeSelect(
      Future<dynamic> Function() query,
    ) async {
      try {
        final rows = await query();
        return List<Map<String, dynamic>>.from(rows as List);
      } catch (_) {
        return const [];
      }
    }

    final results = await Future.wait([
      safeSelect(() => _client.from('profiles').select()),
      safeSelect(() => _client.from('products').select('status')),
      safeSelect(
        () => _client.from('reports').select('id').eq('status', 'pending'),
      ),
    ]);

    final profileList = results[0];
    final productList = results[1];
    final reportList = results[2];

    final uniCounts = <String, int>{};
    int bannedUsers = 0;
    int pendingVerifications = 0;
    for (final p in profileList) {
      if (p['is_banned'] == true) bannedUsers++;
      if (p['verification_status'] == 'pending') pendingVerifications++;
      final uni = (p['university'] as String?)?.trim() ?? '';
      if (uni.isNotEmpty) {
        uniCounts[uni] = (uniCounts[uni] ?? 0) + 1;
      }
    }

    final sortedUnis = uniCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    int activeProducts = 0;
    int soldProducts = 0;
    for (final prod in productList) {
      final status = prod['status'];
      if (status == 'available') activeProducts++;
      if (status == 'sold') soldProducts++;
    }

    return {
      'total_users': profileList.length,
      'banned_users': bannedUsers,
      'total_products': productList.length,
      'active_products': activeProducts,
      'sold_products': soldProducts,
      'pending_reports': reportList.length,
      'pending_verifications': pendingVerifications,
      'university_stats': sortedUnis
          .map((e) => {'university': e.key, 'count': e.value})
          .toList(),
    };
  }

  Future<List<ReportModel>> getReports({String status = 'pending'}) async {
    try {
      final response = await _client
          .from('reports')
          .select('*, products(*, profiles(*)), reporter:profiles!reports_reporter_profile_fkey(*)')
          .eq('status', status)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => ReportModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (_) {
      // Fallback nếu không có quan hệ reporter profile trong schema cache
      final response = await _client
          .from('reports')
          .select('*, products(*, profiles(*))')
          .eq('status', status)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => ReportModel.fromJson(json as Map<String, dynamic>))
          .toList();
    }
  }

  Future<void> resolveReport(String reportId, String newStatus) async {
    final updatedReports = await _client
        .from('reports')
        .update({
          'status': newStatus,
          'resolved_at':
              newStatus == 'pending' ? null : DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', reportId)
        .select('id');
    if (updatedReports.isEmpty) {
      throw StateError('Không tìm thấy báo cáo hoặc không có quyền cập nhật.');
    }
  }

  Future<void> deleteProductAsAdmin(String productId, {String? reportId}) async {
    final deletedProducts = await _client
        .from('products')
        .delete()
        .eq('id', productId)
        .select('id');
    if (deletedProducts.isEmpty) {
      throw StateError('Không tìm thấy sản phẩm hoặc không có quyền xóa.');
    }
    if (reportId != null) {
      await resolveReport(reportId, 'resolved');
    }
  }

  Future<void> banUser(String userId, String reason, {String? reportId}) async {
    await _client.rpc('admin_ban_user', params: {
      'p_user_id': userId,
      'p_reason': reason,
    });
    if (reportId != null) {
      await resolveReport(reportId, 'resolved');
    }
  }

  Future<void> unbanUser(String userId) async {
    await _client.rpc('admin_unban_user', params: {
      'p_user_id': userId,
    });
  }

  Future<List<UserProfile>> getAllUsers({String? query, bool? onlyBanned}) async {
    final response = await _client
        .from('profiles')
        .select()
        .order('created_at', ascending: false);

    var list =
        (response as List).map((json) => UserProfile.fromJson(json)).toList();

    if (onlyBanned == true) {
      list = list.where((u) => u.isBanned).toList();
    }

    if (query != null && query.trim().isNotEmpty) {
      final q = query.trim().toLowerCase();
      list = list.where((u) {
        return u.fullName.toLowerCase().contains(q) ||
            (u.studentId?.toLowerCase().contains(q) ?? false) ||
            u.university.toLowerCase().contains(q);
      }).toList();
    }

    return list;
  }

  Future<List<UserProfile>> getPendingVerifications() async {
    final response = await _client
        .from('profiles')
        .select()
        .eq('is_verified', false)
        .order('updated_at', ascending: false);

    return (response as List)
        .map((json) => UserProfile.fromJson(json as Map<String, dynamic>))
        .where((u) => u.isVerificationPending)
        .toList();
  }

  bool _isMissingColumnError(PostgrestException e) {
    return e.code == '42703' ||
        e.code == 'PGRST204' ||
        e.message.contains('verification_status') ||
        e.message.contains('verification_note');
  }

  Future<void> _updateProfileWithRlsCheck(
    String userId,
    Map<String, dynamic> data,
  ) async {
    final rows = await _client
        .from('profiles')
        .update(data)
        .eq('id', userId)
        .select('id');
    if ((rows as List).isEmpty) {
      throw Exception(
        'Cơ sở dữ liệu chưa có hàm duyệt thẻ SV. Vui lòng chạy lại file docs/database_schema.sql trong Supabase SQL Editor!',
      );
    }
  }

  Future<void> approveStudentVerification(String userId) async {
    try {
      await _client.rpc('admin_approve_student_verification', params: {
        'p_user_id': userId,
      });
    } on PostgrestException catch (e) {
      if (e.code == 'PGRST202' || e.code == '42883') {
        try {
          await _updateProfileWithRlsCheck(userId, {
            'is_verified': true,
            'verification_status': 'approved',
            'verification_note': null,
          });
        } on PostgrestException catch (colErr) {
          if (_isMissingColumnError(colErr)) {
            await _updateProfileWithRlsCheck(userId, {'is_verified': true});
          } else {
            rethrow;
          }
        }
      } else {
        rethrow;
      }
    }
  }

  Future<void> rejectStudentVerification(String userId, String reason) async {
    final cleanReason = reason.trim().isNotEmpty
        ? reason.trim()
        : 'Ảnh thẻ sinh viên chưa rõ nét hoặc không hợp lệ';
    try {
      await _client.rpc('admin_reject_student_verification', params: {
        'p_user_id': userId,
        'p_reason': cleanReason,
      });
    } on PostgrestException catch (e) {
      if (e.code == 'PGRST202' || e.code == '42883') {
        try {
          await _updateProfileWithRlsCheck(userId, {
            'is_verified': false,
            'verification_status': 'rejected',
            'verification_note': cleanReason,
          });
        } on PostgrestException catch (colErr) {
          if (_isMissingColumnError(colErr)) {
            await _updateProfileWithRlsCheck(userId, {
              'is_verified': false,
              'student_card_url': null,
            });
          } else {
            rethrow;
          }
        }
      } else {
        rethrow;
      }
    }
  }
}
