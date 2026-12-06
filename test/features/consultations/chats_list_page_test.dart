import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:naseh_digital/core/di/injection_container.dart';
import 'package:naseh_digital/core/error/app_failure.dart';
import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/core/widgets/no_connection.dart';
import 'package:naseh_digital/features/consultations/domain/entities/consultation.dart';
import 'package:naseh_digital/features/consultations/domain/usecases/get_user_consultations_usecase.dart';
import 'package:naseh_digital/features/consultations/presentation/cubits/chats_list_cubit.dart';
import 'package:naseh_digital/features/consultations/presentation/pages/chats_list_page.dart';
import 'package:naseh_digital/features/consultations/presentation/widgets/chat_empty_states.dart';

class _MockGetConsultations extends Mock
    implements GetUserConsultationsUseCase {}

void main() {
  late _MockGetConsultations getConsultations;

  setUp(() {
    getConsultations = _MockGetConsultations();
    sl.registerFactory<ChatsListCubit>(
      () => ChatsListCubit(getConsultations: getConsultations),
    );
  });

  tearDown(() => sl.reset());

  Future<void> pumpPage(WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: ChatsListPage()));
    await tester.pumpAndSettle();
  }

  Future<void> pullToRefresh(WidgetTester tester, Finder target) async {
    await tester.fling(target, const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
  }

  group('when the user pulls down the chats list', () {
    group('given there are no chats yet', () {
      testWidgets('should reload the consultations', (tester) async {
        when(() => getConsultations())
            .thenAnswer((_) async => const Success(<Consultation>[]));
        await pumpPage(tester);

        await pullToRefresh(tester, find.byType(NoChats));

        verify(() => getConsultations()).called(2);
      });
    });

    group('given the first load failed', () {
      testWidgets('should retry and recover from the no-connection view', (
        tester,
      ) async {
        var calls = 0;
        when(() => getConsultations()).thenAnswer((_) async {
          calls++;
          return calls == 1
              ? const FailureResult<List<Consultation>>(NetworkFailure())
              : const Success(<Consultation>[]);
        });
        await pumpPage(tester);
        expect(find.byType(NoConnection), findsOneWidget);

        await pullToRefresh(tester, find.byType(NoConnection));

        expect(calls, 2);
        expect(find.byType(NoConnection), findsNothing);
        expect(find.byType(NoChats), findsOneWidget);
      });
    });
  });
}
