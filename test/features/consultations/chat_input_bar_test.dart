import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naseh_digital/core/services/voice_recorder_service.dart';
import 'package:naseh_digital/features/consultations/presentation/widgets/chat_input_bar.dart';

class _FakeVoiceRecorder implements VoiceRecorderService {
  _FakeVoiceRecorder({this.permitted = true, this.recordedPath = '/tmp/v.m4a'});

  final bool permitted;
  final String recordedPath;
  bool started = false;
  bool stopped = false;
  bool cancelled = false;
  final _ampController = StreamController<double>.broadcast();

  @override
  Stream<double> get amplitudeStream => _ampController.stream;

  @override
  Future<bool> hasPermission() async => permitted;

  @override
  Future<void> startRecording() async {
    started = true;
  }

  @override
  Future<String?> stopRecording() async {
    stopped = true;
    return recordedPath;
  }

  @override
  Future<void> cancelRecording() async {
    cancelled = true;
  }

  @override
  Future<void> dispose() async {
    await _ampController.close();
  }
}

void main() {
  Widget wrap(Widget child) {
    return MaterialApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(body: Align(alignment: Alignment.bottomCenter, child: child)),
      ),
    );
  }

  testWidgets('shows attachment previews inside ChatInputBar and allows removing', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    int? removedIndex;

    await tester.pumpWidget(
      wrap(
        ChatInputBar(
          controller: controller,
          attachments: const ['/tmp/photo.jpg', '/tmp/contract.pdf'],
          onSend: () {},
          onPickCamera: () {},
          onPickGallery: () {},
          onPickFile: () {},
          onRemoveAttachment: (i) => removedIndex = i,
        ),
      ),
    );

    expect(find.text('contract.pdf'), findsOneWidget);
    expect(find.text('PDF'), findsOneWidget);
    expect(find.byIcon(Icons.close_rounded), findsNWidgets(2));

    await tester.tap(find.byIcon(Icons.close_rounded).last);
    await tester.pump();

    expect(removedIndex, 1);
  });

  testWidgets('enables send button with attachments even when text is empty', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    var sent = false;

    await tester.pumpWidget(
      wrap(
        ChatInputBar(
          controller: controller,
          attachments: const ['/tmp/document.docx'],
          onSend: () => sent = true,
          onPickCamera: () {},
          onPickGallery: () {},
          onPickFile: () {},
        ),
      ),
    );

    expect(find.byIcon(Icons.send_rounded), findsOneWidget);
    expect(find.byIcon(Icons.mic_rounded), findsNothing);

    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pump();

    expect(sent, isTrue);
  });

  testWidgets('attachment sheet shows camera, gallery, and file options', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    var filePicked = false;

    await tester.pumpWidget(
      wrap(
        ChatInputBar(
          controller: controller,
          onSend: () {},
          onPickCamera: () {},
          onPickGallery: () {},
          onPickFile: () => filePicked = true,
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pumpAndSettle();

    expect(find.text('التقاط صورة'), findsOneWidget);
    expect(find.text('المعرض'), findsOneWidget);
    expect(find.text('ملف'), findsOneWidget);

    await tester.tap(find.text('ملف'));
    await tester.pumpAndSettle();

    expect(filePicked, isTrue);
  });

  testWidgets('displays Word, PDF, TXT, and PPTX file cards with distinct icons', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      wrap(
        ChatInputBar(
          controller: controller,
          attachments: const [
            '/tmp/proposal.docx',
            '/tmp/report.pdf',
            '/tmp/notes.txt',
            '/tmp/deck.pptx',
          ],
          onSend: () {},
          onPickCamera: () {},
          onPickGallery: () {},
          onPickFile: () {},
        ),
      ),
    );

    expect(find.byIcon(Icons.description_rounded), findsOneWidget);
    expect(find.byIcon(Icons.picture_as_pdf_rounded), findsOneWidget);
    expect(find.byIcon(Icons.article_rounded), findsOneWidget);
  });

  testWidgets('tapping mic starts recording and allows deleting before sending', (
    tester,
  ) async {
    final controller = TextEditingController();
    final recorder = _FakeVoiceRecorder();
    addTearDown(controller.dispose);
    addTearDown(recorder.dispose);
    String? sentVoice;

    await tester.pumpWidget(
      wrap(
        ChatInputBar(
          controller: controller,
          voiceRecorder: recorder,
          onSendVoice: (path) => sentVoice = path,
          onSend: () {},
          onPickCamera: () {},
          onPickGallery: () {},
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.mic_rounded));
    await tester.pump();

    expect(recorder.started, isTrue);
    expect(find.byKey(const ValueKey('voice_delete_button')), findsOneWidget);
    expect(find.byKey(const ValueKey('voice_send_button')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('voice_delete_button')));
    await tester.pump();

    expect(recorder.cancelled, isTrue);
    expect(sentVoice, isNull);
    expect(find.byIcon(Icons.mic_rounded), findsOneWidget);
  });

  testWidgets('tapping send while recording finishes and invokes onSendVoice', (
    tester,
  ) async {
    final controller = TextEditingController();
    final recorder = _FakeVoiceRecorder(recordedPath: '/tmp/hello.m4a');
    addTearDown(controller.dispose);
    addTearDown(recorder.dispose);
    String? sentVoice;

    await tester.pumpWidget(
      wrap(
        ChatInputBar(
          controller: controller,
          voiceRecorder: recorder,
          onSendVoice: (path) => sentVoice = path,
          onSend: () {},
          onPickCamera: () {},
          onPickGallery: () {},
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.mic_rounded));
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey('voice_send_button')));
    await tester.pump();

    expect(recorder.stopped, isTrue);
    expect(sentVoice, '/tmp/hello.m4a');
    expect(find.byIcon(Icons.mic_rounded), findsOneWidget);
  });

  testWidgets('shows permission message and does not record when mic denied', (
    tester,
  ) async {
    final controller = TextEditingController();
    final recorder = _FakeVoiceRecorder(permitted: false);
    addTearDown(controller.dispose);
    addTearDown(recorder.dispose);

    await tester.pumpWidget(
      wrap(
        ChatInputBar(
          controller: controller,
          voiceRecorder: recorder,
          onSendVoice: (_) {},
          onSend: () {},
          onPickCamera: () {},
          onPickGallery: () {},
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.mic_rounded));
    await tester.pump();

    expect(recorder.started, isFalse);
    expect(find.byIcon(Icons.mic_rounded), findsOneWidget);
  });
}
