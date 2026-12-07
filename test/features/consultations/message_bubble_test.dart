import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naseh_digital/core/di/injection_container.dart';
import 'package:naseh_digital/core/network/app_config.dart';
import 'package:naseh_digital/features/consultations/domain/entities/chat_reply.dart';
import 'package:naseh_digital/features/consultations/presentation/widgets/message_bubble.dart';
import 'package:naseh_digital/features/consultations/presentation/widgets/voice_message_player.dart';

void main() {
  setUp(() {
    if (!sl.isRegistered<AppConfig>()) {
      sl.registerSingleton<AppConfig>(AppConfig.defaults());
    }
  });

  Widget wrap(Widget child) {
    return MaterialApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(body: child),
      ),
    );
  }

  testWidgets('renders VoiceMessagePlayer for remote voice reply', (
    tester,
  ) async {
    const reply = ChatReply(
      id: 1,
      text: '',
      userId: 7,
      consultationId: 10,
      voicePath: 'voice_01.m4a',
    );

    await tester.pumpWidget(wrap(const MessageBubble(reply: reply)));

    expect(find.byType(VoiceMessagePlayer), findsOneWidget);
    expect(find.byKey(const ValueKey('voice_bubble_play_button')), findsOneWidget);
  });

  testWidgets('renders VoiceMessagePlayer for optimistic local voice reply', (
    tester,
  ) async {
    const reply = ChatReply(
      id: 0,
      text: '',
      userId: 7,
      consultationId: 10,
      localVoicePath: '/tmp/local_voice.m4a',
      isSending: true,
    );

    await tester.pumpWidget(wrap(const MessageBubble(reply: reply)));

    expect(find.byType(VoiceMessagePlayer), findsOneWidget);
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
  });
}
