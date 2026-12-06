import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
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
  });
}
