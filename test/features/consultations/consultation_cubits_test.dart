import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:naseh_digital/core/error/app_failure.dart';
import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/core/services/media_picker_service.dart';
import 'package:naseh_digital/features/advisors/domain/entities/consultant.dart';
import 'package:naseh_digital/features/consultations/domain/entities/category.dart';
import 'package:naseh_digital/features/consultations/domain/entities/consultation.dart';
import 'package:naseh_digital/features/consultations/domain/strategies/chat_filter_strategy.dart';
import 'package:naseh_digital/features/consultations/domain/usecases/create_consultation_usecase.dart';
import 'package:naseh_digital/features/consultations/domain/usecases/get_categories_usecase.dart';
import 'package:naseh_digital/features/consultations/domain/usecases/get_user_consultations_usecase.dart';
import 'package:naseh_digital/features/consultations/presentation/cubits/ask_consultation_cubit.dart';
import 'package:naseh_digital/features/consultations/presentation/cubits/ask_consultation_state.dart';
import 'package:naseh_digital/features/consultations/presentation/cubits/categories_cubit.dart';
import 'package:naseh_digital/features/consultations/presentation/cubits/categories_state.dart';
import 'package:naseh_digital/features/consultations/presentation/cubits/chats_list_cubit.dart';
import 'package:naseh_digital/features/consultations/presentation/cubits/chats_list_state.dart';

class _MockGetConsultations extends Mock
    implements GetUserConsultationsUseCase {}

class _MockCreate extends Mock implements CreateConsultationUseCase {}

class _MockPicker extends Mock implements MediaPickerService {}

class _MockGetCategories extends Mock implements GetCategoriesUseCase {}

void main() {
  setUpAll(() {
    registerFallbackValue(MediaSource.camera);
    registerFallbackValue(const Category(id: 0, name: ''));
  });

  group('ChatsListCubit', () {
    late _MockGetConsultations getConsultations;
    const items = [
      Consultation(id: 1, title: 'a', content: '', categoryId: 1),
      Consultation(
        id: 2,
        title: 'b',
        content: '',
        categoryId: 1,
        unreadCount: 1,
        isFavorite: true,
      ),
    ];

    setUp(() => getConsultations = _MockGetConsultations());

    blocTest<ChatsListCubit, ChatsListState>(
      'load emits loading then loaded',
      setUp: () => when(() => getConsultations())
          .thenAnswer((_) async => const Success(items)),
      build: () => ChatsListCubit(getConsultations: getConsultations),
      act: (cubit) => cubit.load(),
      verify: (cubit) {
        expect(cubit.state.status, ChatsListStatus.loaded);
        expect(cubit.state.all, items);
        expect(cubit.state.unreadCount, 1);
      },
    );

    blocTest<ChatsListCubit, ChatsListState>(
      'failure keeps the error',
      setUp: () => when(() => getConsultations()).thenAnswer(
        (_) async => const FailureResult(NetworkFailure()),
      ),
      build: () => ChatsListCubit(getConsultations: getConsultations),
      act: (cubit) => cubit.load(),
      verify: (cubit) {
        expect(cubit.state.status, ChatsListStatus.failure);
        expect(cubit.state.failure, const NetworkFailure());
      },
    );

    blocTest<ChatsListCubit, ChatsListState>(
      'selectFilter changes the visible list',
      setUp: () => when(() => getConsultations())
          .thenAnswer((_) async => const Success(items)),
      build: () => ChatsListCubit(getConsultations: getConsultations),
      act: (cubit) async {
        await cubit.load();
        cubit.selectFilter(ChatFilter.favorites);
      },
      verify: (cubit) {
        expect(cubit.state.visible.map((c) => c.id), [2]);
      },
    );
  });

  group('AskConsultationCubit', () {
    late _MockCreate create;
    late _MockPicker picker;
    const category = Category(id: 3, name: 'x');

    setUp(() {
      create = _MockCreate();
      picker = _MockPicker();
    });

    AskConsultationCubit build() => AskConsultationCubit(
          category: category,
          createConsultation: create,
          mediaPicker: picker,
        );

    blocTest<AskConsultationCubit, AskConsultationState>(
      'allows at most two attachments and ignores cancelled picks',
      setUp: () {
        var n = 0;
        when(() => picker.pickImage(any())).thenAnswer((_) async {
          n++;
          return n == 1 ? null : '/tmp/$n.png';
        });
      },
      build: build,
      act: (cubit) async {
        await cubit.addAttachment(MediaSource.camera); // cancelled
        await cubit.addAttachment(MediaSource.camera);
        await cubit.addAttachment(MediaSource.gallery);
        await cubit.addAttachment(MediaSource.gallery); // over the limit
      },
      verify: (cubit) {
        expect(cubit.state.attachments, ['/tmp/2.png', '/tmp/3.png']);
        expect(cubit.state.canAddAttachment, isFalse);
      },
    );

    blocTest<AskConsultationCubit, AskConsultationState>(
      'removeAttachment ignores bad indexes',
      setUp: () =>
          when(() => picker.pickImage(any())).thenAnswer((_) async => '/a'),
      build: build,
      act: (cubit) async {
        await cubit.addAttachment(MediaSource.camera);
        cubit.removeAttachment(5);
        cubit.removeAttachment(0);
      },
      verify: (cubit) => expect(cubit.state.attachments, isEmpty),
    );

    blocTest<AskConsultationCubit, AskConsultationState>(
      'submit success',
      setUp: () => when(() => create(
            category: category,
            title: 't',
            content: 'c',
            consultantId: 0,
            imageFilePaths: const [],
          )).thenAnswer((_) async => const Success(null)),
      build: build,
      act: (cubit) => cubit.submit(title: 't', content: 'c'),
      expect: () => [
        const AskConsultationState(status: AskStatus.sending),
        const AskConsultationState(status: AskStatus.sent),
      ],
    );

    blocTest<AskConsultationCubit, AskConsultationState>(
      'submit forwards selected consultant id',
      setUp: () => when(() => create(
            category: category,
            title: 't',
            content: 'c',
            consultantId: 5,
            imageFilePaths: const [],
          )).thenAnswer((_) async => const Success(null)),
      build: () => AskConsultationCubit(
        category: category,
        consultant: const Consultant(id: 5, name: 'Dr Ali', image: ''),
        createConsultation: create,
        mediaPicker: picker,
      ),
      act: (cubit) => cubit.submit(title: 't', content: 'c'),
      expect: () => [
        const AskConsultationState(status: AskStatus.sending),
        const AskConsultationState(status: AskStatus.sent),
      ],
    );

    blocTest<AskConsultationCubit, AskConsultationState>(
      'submit failure',
      setUp: () => when(() => create(
            category: any(named: 'category'),
            title: any(named: 'title'),
            content: any(named: 'content'),
            consultantId: any(named: 'consultantId'),
            imageFilePaths: any(named: 'imageFilePaths'),
          )).thenAnswer((_) async => const FailureResult(NetworkFailure())),
      build: build,
      act: (cubit) => cubit.submit(title: 't', content: 'c'),
      verify: (cubit) {
        expect(cubit.state.status, AskStatus.failure);
        expect(cubit.state.failure, const NetworkFailure());
      },
    );
  });

  group('CategoriesCubit', () {
    late _MockGetCategories getCategories;
    const list = [Category(id: 1, name: 'a')];

    setUp(() => getCategories = _MockGetCategories());

    test('uses the provided categories without loading', () async {
      final cubit =
          CategoriesCubit(getCategories: getCategories, initial: list);
      await cubit.load();
      expect(cubit.state.status, CategoriesStatus.loaded);
      expect(cubit.state.categories, list);
      verifyNever(() => getCategories());
    });

    test('loads when nothing was provided', () async {
      when(() => getCategories()).thenAnswer((_) async => const Success(list));
      final cubit = CategoriesCubit(getCategories: getCategories);
      await cubit.load();
      expect(cubit.state.categories, list);
    });

    test('reports failure', () async {
      when(() => getCategories()).thenAnswer(
        (_) async => const FailureResult(NetworkFailure()),
      );
      final cubit = CategoriesCubit(getCategories: getCategories);
      await cubit.load();
      expect(cubit.state.status, CategoriesStatus.failure);
    });
  });
}
