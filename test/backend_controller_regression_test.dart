import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:hue_campus_trade/features/admin/controllers/admin_controller.dart';
import 'package:hue_campus_trade/features/chat/controllers/chat_controller.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _SignedInAuth extends Fake implements GoTrueClient {
  @override
  User get currentUser => const User(
    id: 'buyer-fixture',
    appMetadata: {},
    userMetadata: {},
    aud: 'authenticated',
    createdAt: '2026-01-01T00:00:00Z',
  );
}

class _OfflineSupabase extends Fake implements SupabaseClient {
  _OfflineSupabase(this.inner);
  final SupabaseClient inner;

  @override
  final auth = _SignedInAuth();

  @override
  SupabaseQueryBuilder from(String table) => inner.from(table);
}

http.Response _json(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json'},
);

void main() {
  SupabaseClient testClient(Future<http.Response> Function(http.Request) run) {
    final mock = MockClient((request) async {
      final response = await run(request);
      return http.Response.bytes(
        response.bodyBytes,
        response.statusCode,
        request: request,
        headers: response.headers,
      );
    });
    final client = SupabaseClient(
      'https://example.invalid',
      'test-key',
      httpClient: mock,
    );
    addTearDown(client.dispose);
    return client;
  }

  test('chat reuses the pre-existing room without a write', () async {
    var calls = 0;
    final client = testClient((request) async {
      calls++;
      expect(request.method, 'GET');
      expect(request.url.path, '/rest/v1/chat_rooms');
      expect(request.url.queryParameters['product_id'], 'eq.listing');
      expect(request.url.queryParameters['buyer_id'], 'eq.buyer-fixture');
      return _json([
        {'id': 'existing-room'},
      ]);
    });

    final chat = ChatController(_OfflineSupabase(client));
    expect(
      await chat.getOrCreateChatRoom(
        productId: 'listing',
        sellerId: 'seller-fixture',
      ),
      'existing-room',
    );
    expect(calls, 1);
  });

  test('chat reloads the room after a concurrent creation conflict', () async {
    final methods = <String>[];
    final client = testClient((request) async {
      methods.add(request.method);
      if (methods.length == 1) return _json([]);
      if (methods.length == 2) {
        expect(jsonDecode(request.body), containsPair('product_id', 'listing'));
        return _json({'code': '23505', 'message': 'duplicate room'}, 409);
      }
      return _json([
        {'id': 'winner-room'},
      ]);
    });

    final chat = ChatController(_OfflineSupabase(client));
    expect(
      await chat.getOrCreateChatRoom(
        productId: 'listing',
        sellerId: 'seller-fixture',
      ),
      'winner-room',
    );
    expect(methods, ['GET', 'POST', 'GET']);
  });

  test('chat does not retry creation after a permission error', () async {
    final methods = <String>[];
    final client = testClient((request) async {
      methods.add(request.method);
      if (request.method == 'GET') return _json([]);
      return _json({'code': '42501', 'message': 'denied'}, 403);
    });

    final chat = ChatController(_OfflineSupabase(client));
    await expectLater(
      chat.getOrCreateChatRoom(
        productId: 'listing',
        sellerId: 'seller-fixture',
      ),
      throwsA(isA<PostgrestException>().having((e) => e.code, 'code', '42501')),
    );
    expect(methods, ['GET', 'POST']);
  });

  test('chat sends once and leaves room timestamps to the database', () async {
    final requests = <http.Request>[];
    final client = testClient((request) async {
      requests.add(request);
      return http.Response('', 201);
    });

    final chat = ChatController(_OfflineSupabase(client));
    await chat.sendMessage(roomId: 'room', content: '   ');
    await chat.sendMessage(roomId: 'room', content: '  Hello  ');
    expect(requests, hasLength(1));
    expect(requests.single.url.path, '/rest/v1/messages');
    expect(requests.single.method, 'POST');
    expect(jsonDecode(requests.single.body), containsPair('content', 'Hello'));
  });

  test(
    'moderation does not close a report if no listing was deleted',
    () async {
      final paths = <String>[];
      final client = testClient((request) async {
        paths.add(request.url.path);
        expect(request.method, 'DELETE');
        return _json([]);
      });

      await expectLater(
        AdminController(client)
            .deleteProductAsAdmin('listing', reportId: 'report'),
        throwsStateError,
      );
      expect(paths, ['/rest/v1/products']);
    },
  );

  test('moderation sets closure time and clears it if reopened', () async {
    final changes = <Map<String, Object?>>[];
    final client = testClient((request) async {
      expect(request.method, 'PATCH');
      expect(request.url.path, '/rest/v1/reports');
      changes.add(Map<String, Object?>.from(jsonDecode(request.body) as Map));
      return _json([
        {'id': 'report'},
      ]);
    });

    final admin = AdminController(client);
    await admin.resolveReport('report', 'resolved');
    await admin.resolveReport('report', 'pending');
    expect(changes.first['status'], 'resolved');
    expect(
      DateTime.parse(changes.first['resolved_at']! as String).isUtc,
      isTrue,
    );
    expect(changes.last, containsPair('resolved_at', null));
  });
}
