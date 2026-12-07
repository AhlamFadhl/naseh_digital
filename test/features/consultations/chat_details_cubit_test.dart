import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:naseh_digital/core/error/app_failure.dart';
import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/core/services/media_picker_service.dart';
import 'package:naseh_digital/features/consultations/domain/entities/chat_reply.dart';
import 'package:naseh_digital/features/consultations/domain/entities/consultation.dart';
import 'package:naseh_digital/features/consultations/domain/usecases/get_consultation_replies_usecase.dart';
import 'package:naseh_digital/features/consultations/domain/usecases/mark_replies_read_usecase.dart';
import 'package:naseh_digital/features/consultations/domain/usecases/send_chat_reply_usecase.dart';
import 'package:naseh_digital/features/consultations/domain/usecases/submit_review_usecase.dart';
import 'package:naseh_digital/features/consultations/domain/usecases/toggle_favorite_usecase.dart';
import 'package:naseh_digital/features/consultations/presentation/cubits/chat_details_cubit.dart';

class _MockGetReplies extends Mock implements GetConsultationRepliesUseCase {}

class _MockMarkRead extends Mock implements MarkRepliesReadUseCase {}

class _MockSendReply extends Mock implements SendChatReplyUseCase {}

class _MockToggleFavorite extends Mock implements ToggleFavoriteUseCase {}

class _MockSubmitReview extends Mock implements SubmitReviewUseCase {}

class _MockMediaPicker extends Mock implements MediaPickerService {}

void main() {
  late _MockGetReplies getReplies;
  late _MockMarkRead markRead;
  late _MockSendReply sendReply;
  late _MockToggleFavorite toggleFavorite;
  late _MockSubmitReview submitReview;
  late _MockMediaPicker mediaPicker;

  const unassignedConsultation = Consultation(
    id: 10,
    title: 'سؤال',
    content: 'محتوى السؤال',
    categoryId: 1,
    categoryName: 'تسويقية',
    userId: 7,
    consultantId: 0,
  );

  const questionReply = ChatReply(
    id: 0,
    text: 'محتوى السؤال',
    userId: 7,
    consultationId: 10,
    consultantId: 0,
  );

  const newReply = ChatReply(
    id: 99,
    text: 'رد جديد',
    userId: 7,
    consultationId: 10,
    consultantId: 0,
  );

  setUpAll(() {
    registerFallbackValue(unassignedConsultation);
  });

  setUp(() {
    getReplies = _MockGetReplies();
    markRead = _MockMarkRead();
    sendReply = _MockSendReply();
    toggleFavorite = _MockToggleFavorite();
    submitReview = _MockSubmitReview();
    mediaPicker = _MockMediaPicker();
    when(() => markRead(any())).thenAnswer((_) async => const Success(null));
  });

  ChatDetailsCubit buildCubit(Consultation consultation) => ChatDetailsCubit(
    consultation: consultation,
    getReplies: getReplies,
    markRead: markRead,
    sendReply: sendReply,
    toggleFavorite: toggleFavorite,
    submitReview: submitReview,
    mediaPicker: mediaPicker,
  );

  group('when the user sends a reply', () {
    group('given the consultation has no assigned consultant yet', () {
      test(
        'should reload replies from the server and show the new message',
        () async {
          var calls = 0;
          when(() => getReplies(unassignedConsultation)).thenAnswer((_) async {
            calls++;
            return calls == 1
                ? const Success([questionReply])
                : const Success([questionReply, newReply]);
          });
          when(
            () => sendReply(
              consultation: unassignedConsultation,
              text: 'رد جديد',
              imageFilePaths: const [],
            ),
          ).thenAnswer((_) async => const Success(null));

          final cubit = buildCubit(unassignedConsultation);
          addTearDown(cubit.close);

          await cubit.start();
          final sent = await cubit.sendReply('رد جديد');
          await Future<void>.delayed(Duration.zero);

          expect(sent, isTrue);
          expect(cubit.state.replies, [questionReply, newReply]);
          verify(() => getReplies(unassignedConsultation)).called(2);
        },
      );
    });

    group('given attachments are selected', () {
      test(
        'should add a device file attachment and send without text',
        () async {
          const filePath = '/tmp/report.pdf';
          when(() => mediaPicker.pickFile()).thenAnswer((_) async => filePath);
          when(() => getReplies(unassignedConsultation)).thenAnswer(
            (_) async => const Success([questionReply]),
          );
          when(
            () => sendReply(
              consultation: unassignedConsultation,
              text: '',
              imageFilePaths: const [filePath],
            ),
          ).thenAnswer((_) async => const Success(null));

          final cubit = buildCubit(unassignedConsultation);
          addTearDown(cubit.close);

          await cubit.addFileAttachment();
          expect(cubit.state.attachments, [filePath]);

          final sent = await cubit.sendReply('');
          await Future<void>.delayed(Duration.zero);

          expect(sent, isTrue);
          expect(cubit.state.attachments, isEmpty);
          verify(
            () => sendReply(
              consultation: unassignedConsultation,
              text: '',
              imageFilePaths: const [filePath],
            ),
          ).called(1);
        },
      );

      test(
        'should send attachments together with text',
        () async {
          const imagePath = '/tmp/photo.jpg';
          when(() => mediaPicker.pickImage(MediaSource.camera))
              .thenAnswer((_) async => imagePath);
          when(() => getReplies(unassignedConsultation)).thenAnswer(
            (_) async => const Success([questionReply]),
          );
          when(
            () => sendReply(
              consultation: unassignedConsultation,
              text: 'مع صورة',
              imageFilePaths: const [imagePath],
            ),
          ).thenAnswer((_) async => const Success(null));

          final cubit = buildCubit(unassignedConsultation);
          addTearDown(cubit.close);

          await cubit.addAttachment(MediaSource.camera);
          final sent = await cubit.sendReply('مع صورة');
          await Future<void>.delayed(Duration.zero);

          expect(sent, isTrue);
          expect(cubit.state.attachments, isEmpty);
        },
      );
    });

    group('given neither text nor attachments are provided', () {
      test('should reject with validation notice', () async {
        final cubit = buildCubit(unassignedConsultation);
        addTearDown(cubit.close);

        final sent = await cubit.sendReply('   ');

        expect(sent, isFalse);
        expect(cubit.state.notice, isNotNull);
        verifyNever(
          () => sendReply(
            consultation: any(named: 'consultation'),
            text: any(named: 'text'),
            imageFilePaths: any(named: 'imageFilePaths'),
            voiceFilePath: any(named: 'voiceFilePath'),
          ),
        );
      });
    });

    group('given a voice message is recorded', () {
      test(
        'should send voiceFilePath and reload replies on success',
        () async {
          const voicePath = '/tmp/voice_1.m4a';
          const voiceReply = ChatReply(
            id: 101,
            text: '',
            userId: 7,
            consultationId: 10,
            consultantId: 0,
            voicePath: 'voice_1.m4a',
          );
          when(() => getReplies(unassignedConsultation)).thenAnswer(
            (_) async => const Success([questionReply, voiceReply]),
          );
          when(
            () => sendReply(
              consultation: unassignedConsultation,
              text: '',
              voiceFilePath: voicePath,
            ),
          ).thenAnswer((_) async => const Success(null));

          final cubit = buildCubit(unassignedConsultation);
          addTearDown(cubit.close);

          final sent = await cubit.sendVoiceReply(voicePath);
          await Future<void>.delayed(Duration.zero);

          expect(sent, isTrue);
          expect(cubit.state.replies, [questionReply, voiceReply]);
          verify(
            () => sendReply(
              consultation: unassignedConsultation,
              text: '',
              voiceFilePath: voicePath,
            ),
          ).called(1);
        },
      );

      test(
        'should remove optimistic voice reply and emit notice on failure',
        () async {
          const voicePath = '/tmp/voice_fail.m4a';
          when(
            () => sendReply(
              consultation: unassignedConsultation,
              text: '',
              voiceFilePath: voicePath,
            ),
          ).thenAnswer(
            (_) async => const FailureResult(NetworkFailure('خطأ في الشبكة')),
          );

          final cubit = buildCubit(unassignedConsultation);
          addTearDown(cubit.close);

          final sent = await cubit.sendVoiceReply(voicePath);

          expect(sent, isFalse);
          expect(cubit.state.replies, isEmpty);
          expect(cubit.state.notice, isNotNull);
        },
      );
    });
  });
}
