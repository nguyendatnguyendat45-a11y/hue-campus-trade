import 'dart:async';

import 'package:hue_campus_trade/features/admin/controllers/admin_controller.dart';
import 'package:hue_campus_trade/features/admin/views/admin_portal_screen.dart';
import 'package:hue_campus_trade/features/auth/controllers/auth_controller.dart';
import 'package:hue_campus_trade/features/auth/views/auth_gate.dart';
import 'package:hue_campus_trade/features/home/views/home_screen.dart';
import 'package:hue_campus_trade/features/product/controllers/product_controller.dart';
import 'package:hue_campus_trade/features/product/models/category.dart';
import 'package:hue_campus_trade/features/product/models/product.dart';
import 'package:hue_campus_trade/features/profile/models/user_profile.dart';
import 'package:hue_campus_trade/features/profile/views/account_settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Session _makeSession(String userId, String email) {
  return Session(
    accessToken: 'token-$userId',
    tokenType: 'bearer',
    user: User(
      id: userId,
      appMetadata: const {},
      userMetadata: const {},
      aud: 'authenticated',
      email: email,
      createdAt: '2026-01-01T00:00:00Z',
    ),
  );
}

class _FakeAuthController implements AuthController {
  @override
  Future<void> updateLastSeen() async {}

  @override
  Future<void> signOut() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeGoTrueClient extends Fake implements GoTrueClient {
  User? current;

  @override
  User? get currentUser => current;
}

class _FakeSupabaseClient extends Fake implements SupabaseClient {
  final _FakeGoTrueClient _auth = _FakeGoTrueClient();

  @override
  GoTrueClient get auth => _auth;
}

void main() {
  group('private login identifier', () {
    final auth = AuthController(_FakeSupabaseClient());

    test('normalizes email without a lookup', () async {
      expect(
        await auth.resolveEmailFromIdentifier('  Student@HUSC.EDU.VN '),
        'student@husc.edu.vn',
      );
    });

    test('rejects student IDs and invalid email without a lookup', () async {
      await expectLater(
        auth.resolveEmailFromIdentifier('MSV0001'),
        throwsA(isA<AuthException>()),
      );
      await expectLater(
        auth.resolveEmailFromIdentifier('invalid@'),
        throwsA(isA<AuthException>()),
      );
    });
  });

  group('currentUserIdProvider & auth transitions', () {
    test('rebuilds dependents after signedOut -> signedIn without rebuilding on tokenRefreshed', () async {
      final controller = StreamController<AuthState>.broadcast();
      final fakeClient = _FakeSupabaseClient();
      var dependentBuilds = 0;

      final dependentProvider = Provider<String?>((ref) {
        dependentBuilds++;
        final userId = ref.watch(currentUserIdProvider);
        if (userId == null) return null;
        return 'user:$userId';
      });

      final container = ProviderContainer(
        overrides: [
          supabaseClientProvider.overrideWithValue(fakeClient),
          authStateProvider.overrideWith((ref) => controller.stream),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await controller.close();
      });

      // Keep provider subscribed
      final sub = container.listen(dependentProvider, (_, _) {});
      addTearDown(sub.close);

      // Initially loading with currentUser == null
      expect(container.read(currentUserIdProvider), isNull);
      expect(container.read(dependentProvider), isNull);
      expect(dependentBuilds, 1);

      // 1. Student signs in
      final studentSession = _makeSession('student-1', '23t1080051@husc.edu.vn');
      fakeClient._auth.current = studentSession.user;
      controller.add(AuthState(AuthChangeEvent.signedIn, studentSession));
      await Future<void>.delayed(Duration.zero);

      expect(container.read(currentUserIdProvider), 'student-1');
      expect(container.read(dependentProvider), 'user:student-1');
      expect(dependentBuilds, 2);

      // 2. Same user token refresh should NOT rebuild dependent
      controller.add(AuthState(AuthChangeEvent.tokenRefreshed, studentSession));
      await Future<void>.delayed(Duration.zero);

      expect(container.read(currentUserIdProvider), 'student-1');
      expect(dependentBuilds, 2);

      // 3. Sign out -> userId becomes null
      fakeClient._auth.current = null;
      controller.add(AuthState(AuthChangeEvent.signedOut, null));
      await Future<void>.delayed(Duration.zero);

      expect(container.read(currentUserIdProvider), isNull);
      expect(container.read(dependentProvider), isNull);
      expect(dependentBuilds, 3);

      // 4. Admin signs in after null -> dependent MUST rebuild again (was previously stuck at null!)
      final adminSession = _makeSession('admin-1', 'admin@hueuni.edu.vn');
      fakeClient._auth.current = adminSession.user;
      controller.add(AuthState(AuthChangeEvent.signedIn, adminSession));
      await Future<void>.delayed(Duration.zero);

      expect(container.read(currentUserIdProvider), 'admin-1');
      expect(container.read(dependentProvider), 'user:admin-1');
      expect(dependentBuilds, 4);
    });
  });

  group('AuthGate role routing', () {
    testWidgets('does not route to HomeScreen with an unavailable profile', (
      tester,
    ) async {
      final session = _makeSession('student-1', 'student@example.invalid');
      var loads = 0;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authStateProvider.overrideWith(
              (ref) => Stream.value(AuthState(AuthChangeEvent.signedIn, session)),
            ),
            currentProfileProvider.overrideWith((ref) async {
              loads++;
              return null;
            }),
          ],
          child: const MaterialApp(home: AuthGate()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsNothing);
      expect(find.text('Không thể tải hồ sơ. Vui lòng thử lại.'), findsOneWidget);

      final previousLoads = loads;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(loads, previousLoads + 1);
    });

    testWidgets('routes matching admin profile to AdminPortalScreen', (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final adminSession = _makeSession('admin-1', 'admin@hueuni.edu.vn');
      final adminProfile = UserProfile(
        id: 'admin-1',
        fullName: 'Quản trị viên ĐH Huế',
        university: 'Đại học Huế',
        role: 'admin',
        isVerified: true,
      );
      final fakeClient = _FakeSupabaseClient().._auth.current = adminSession.user;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            supabaseClientProvider.overrideWithValue(fakeClient),
            authControllerProvider.overrideWithValue(_FakeAuthController()),
            authStateProvider.overrideWith(
              (ref) => Stream.value(AuthState(AuthChangeEvent.signedIn, adminSession)),
            ),
            currentProfileProvider.overrideWith((ref) async => adminProfile),
            adminStatsProvider.overrideWith((ref) async => <String, dynamic>{}),
            adminPendingVerificationsProvider.overrideWith((ref) async => []),
            adminReportsProvider.overrideWith((ref) async => []),
            adminUsersProvider.overrideWith((ref) async => [adminProfile]),
          ],
          child: const MaterialApp(home: AuthGate()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AdminPortalScreen), findsOneWidget);
      expect(find.byType(HomeScreen), findsNothing);
    });

    testWidgets(
      'shows loading instead of HomeScreen when profile is loading with stale previous student profile',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final authController = StreamController<AuthState>.broadcast();
        final adminProfileCompleter = Completer<UserProfile?>();
        final fakeClient = _FakeSupabaseClient();

        final studentSession = _makeSession('student-1', '23t1080051@husc.edu.vn');
        final studentProfile = UserProfile(
          id: 'student-1',
          fullName: 'Sinh viên A',
          university: 'Trường Đại học Khoa học',
          role: 'student',
        );

        final adminSession = _makeSession('admin-1', 'admin@hueuni.edu.vn');
        final adminProfile = UserProfile(
          id: 'admin-1',
          fullName: 'Quản trị viên ĐH Huế',
          university: 'Đại học Huế',
          role: 'admin',
          isVerified: true,
        );

        addTearDown(() async {
          await authController.close();
        });

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              supabaseClientProvider.overrideWithValue(fakeClient),
              authControllerProvider.overrideWithValue(_FakeAuthController()),
              authStateProvider.overrideWith((ref) => authController.stream),
              currentProfileProvider.overrideWith((ref) {
                final userId = ref.watch(currentUserIdProvider);
                if (userId == 'student-1') return Future.value(studentProfile);
                if (userId == 'admin-1') return adminProfileCompleter.future;
                return Future.value(null);
              }),
              categoriesProvider.overrideWith((ref) async => <CategoryModel>[]),
              productsProvider.overrideWith((ref) async => <ProductModel>[]),
              savedProductIdsProvider.overrideWith(_FakeSavedIdsNotifier.new),
              adminStatsProvider.overrideWith((ref) async => <String, dynamic>{}),
              adminPendingVerificationsProvider.overrideWith((ref) async => []),
              adminReportsProvider.overrideWith((ref) async => []),
              adminUsersProvider.overrideWith((ref) async => [adminProfile]),
            ],
            child: const MaterialApp(home: AuthGate()),
          ),
        );

        // 1. Student logs in -> HomeScreen
        fakeClient._auth.current = studentSession.user;
        authController.add(AuthState(AuthChangeEvent.signedIn, studentSession));
        await tester.pump();
        await tester.pumpAndSettle();

        expect(find.byType(HomeScreen), findsOneWidget);
        expect(find.byType(AdminPortalScreen), findsNothing);

        // 2. Switch to admin session while admin profile is still loading
        fakeClient._auth.current = adminSession.user;
        authController.add(AuthState(AuthChangeEvent.signedIn, adminSession));
        await tester.pump();
        await tester.pump();

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(find.byType(HomeScreen), findsNothing);
        expect(find.byType(AdminPortalScreen), findsNothing);

        // 3. Admin profile resolves -> AdminPortalScreen
        adminProfileCompleter.complete(adminProfile);
        await tester.pumpAndSettle();

        expect(find.byType(AdminPortalScreen), findsOneWidget);
        expect(find.byType(HomeScreen), findsNothing);
      },
    );

    testWidgets(
      'AdminPortalScreen displays Duyệt thẻ SV tab with pending count and approve/reject actions',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final pendingStudent = UserProfile(
          id: 'sv-pending-1',
          fullName: 'Nguyễn Anh Tuấn',
          studentId: '23T1080089',
          university: 'Trường Đại học Khoa học',
          isVerified: false,
          verificationStatus: 'pending',
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authControllerProvider.overrideWithValue(_FakeAuthController()),
              adminStatsProvider.overrideWith((ref) async => <String, dynamic>{}),
              adminPendingVerificationsProvider
                  .overrideWith((ref) async => [pendingStudent]),
              adminReportsProvider.overrideWith((ref) async => []),
              adminUsersProvider.overrideWith((ref) async => [pendingStudent]),
            ],
            child: const MaterialApp(home: AdminPortalScreen()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Duyệt thẻ SV'), findsOneWidget);
        expect(find.text('1'), findsOneWidget);

        await tester.tap(find.text('Duyệt thẻ SV'));
        await tester.pumpAndSettle();

        expect(find.text('Nguyễn Anh Tuấn'), findsOneWidget);
        expect(find.textContaining('23T1080089'), findsOneWidget);
        expect(find.text('Từ chối'), findsOneWidget);
        expect(find.text('Duyệt tích xanh'), findsOneWidget);
      },
    );
  });

  group('AccountSettingsScreen verification states', () {
    testWidgets('shows pending state when student card is awaiting admin approval', (tester) async {
      final session = _makeSession('sv-1', 'sv1@gmail.com');
      final fakeClient = _FakeSupabaseClient().._auth.current = session.user;
      final pendingProfile = UserProfile(
        id: 'sv-1',
        fullName: 'Nguyễn Anh Tuấn',
        studentId: '23T1080089',
        university: 'Trường Đại học Khoa học',
        isVerified: false,
        verificationStatus: 'pending',
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            supabaseClientProvider.overrideWithValue(fakeClient),
            currentProfileProvider.overrideWith((ref) async => pendingProfile),
          ],
          child: const MaterialApp(home: AccountSettingsScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Đang chờ Admin duyệt thẻ SV'), findsOneWidget);
      expect(find.text('Gửi lại ảnh thẻ khác'), findsOneWidget);
    });

    testWidgets('shows rejected state and admin note when verification was rejected', (tester) async {
      final session = _makeSession('sv-2', 'sv2@gmail.com');
      final fakeClient = _FakeSupabaseClient().._auth.current = session.user;
      final rejectedProfile = UserProfile(
        id: 'sv-2',
        fullName: 'Trần Văn B',
        studentId: '23T1080099',
        university: 'Trường Đại học Khoa học',
        isVerified: false,
        verificationStatus: 'rejected',
        verificationNote: 'Ảnh thẻ bị mờ không đọc được MSSV',
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            supabaseClientProvider.overrideWithValue(fakeClient),
            currentProfileProvider.overrideWith((ref) async => rejectedProfile),
          ],
          child: const MaterialApp(home: AccountSettingsScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Yêu cầu xác thực bị từ chối'), findsOneWidget);
      expect(
        find.textContaining('Ảnh thẻ bị mờ không đọc được MSSV'),
        findsOneWidget,
      );
      expect(find.text('Tải lại ảnh thẻ SV'), findsOneWidget);
    });
  });
}

class _FakeSavedIdsNotifier extends SavedProductIdsNotifier {
  @override
  List<String> build() => const [];
}
