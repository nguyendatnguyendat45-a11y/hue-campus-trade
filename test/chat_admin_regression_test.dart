import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hue_campus_trade/features/auth/controllers/auth_controller.dart';
import 'package:hue_campus_trade/features/chat/controllers/chat_controller.dart';
import 'package:hue_campus_trade/features/chat/models/message_model.dart';
import 'package:hue_campus_trade/features/chat/views/chat_detail_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeAuth extends Fake implements GoTrueClient {
  @override
  User? get currentUser => null;
}

class _FakeSupabaseClient extends Fake implements SupabaseClient {
  @override
  final auth = _FakeAuth();
}

class _PendingChatController extends Fake implements ChatController {
  final sendResult = Completer<void>();
  String? attemptedContent;

  @override
  Future<void> sendMessage({
    required String roomId,
    required String content,
  }) {
    attemptedContent = content;
    return sendResult.future;
  }
}

void main() {
  testWidgets('failed chat send does not erase a newer draft', (tester) async {
    final chat = _PendingChatController();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          supabaseClientProvider.overrideWithValue(_FakeSupabaseClient()),
          chatControllerProvider.overrideWithValue(chat),
          messagesStreamProvider('room').overrideWith(
            (ref) => Stream.value(const <MessageModel>[]),
          ),
        ],
        child: const MaterialApp(home: ChatDetailScreen(roomId: 'room')),
      ),
    );
    await tester.pumpAndSettle();

    final composer = find.byType(TextField);
    await tester.enterText(composer, 'First draft');
    await tester.tap(find.byIcon(Icons.send_rounded));
    expect(chat.attemptedContent, 'First draft');

    await tester.enterText(composer, 'New draft');
    chat.sendResult.completeError(StateError('Sending failed in test'));
    await tester.pump();

    expect(tester.widget<TextField>(composer).controller!.text, 'New draft');
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
