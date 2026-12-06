import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:naseh_digital/core/error/app_failure.dart';
import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/core/storage/session_manager.dart';
import 'package:naseh_digital/features/advisors/domain/entities/consultant.dart';
import 'package:naseh_digital/features/advisors/presentation/cubits/advisors_cubit.dart';
import 'package:naseh_digital/features/advisors/presentation/cubits/advisors_state.dart';
import 'package:naseh_digital/features/auth/domain/entities/user.dart';
import 'package:naseh_digital/features/home/domain/entities/home_dashboard.dart';
import 'package:naseh_digital/features/home/domain/repositories/last_seen_notification_store.dart';
import 'package:naseh_digital/features/home/domain/usecases/fetch_home_dashboard_usecase.dart';
import 'package:naseh_digital/features/home/presentation/cubits/home_cubit.dart';
import 'package:naseh_digital/features/home/presentation/cubits/home_state.dart';

class _MockFetch extends Mock implements FetchHomeDashboardUseCase {}

class _MockSession extends Mock implements SessionManager {}

class _FakeStore implements LastSeenNotificationStore {
  _FakeStore(this.value);

  final int value;

  @override
  int read() => value;

  @override
  Future<void> write(int notificationId) async {}
}

void main() {
  group('AdvisorsCubit', () {
    const all = [
      Consultant(id: 1, name: 'Ali', image: ''),
      Consultant(id: 2, name: 'Sara', image: ''),
    ];

    blocTest<AdvisorsCubit, AdvisorsState>(
      'search narrows and an empty query restores the list',
      build: () => AdvisorsCubit(consultants: all),
      act: (cubit) {
        cubit.search('Sara');
        cubit.search('');
      },
      expect: () => [
        const AdvisorsState(all: all, visible: [
          Consultant(id: 2, name: 'Sara', image: ''),
        ]),
        const AdvisorsState(all: all, visible: all),
      ],
    );
  });

  group('HomeCubit', () {
    late _MockFetch fetch;
    late _MockSession session;
    const user = User(id: 1, name: 'A', email: 'a@a.com');

    setUp(() {
      fetch = _MockFetch();
      session = _MockSession();
      when(() => session.currentUser).thenReturn(user);
    });

    HomeCubit build({int lastSeen = 5}) => HomeCubit(
          fetchDashboard: fetch,
          session: session,
          lastSeenNotification: _FakeStore(lastSeen),
        );

    blocTest<HomeCubit, HomeState>(
      'loaded dashboard flags a newer notification',
      setUp: () => when(() => fetch()).thenAnswer(
        (_) async => const Success(HomeDashboard(latestNotificationId: 9)),
      ),
      build: build,
      act: (cubit) => cubit.load(),
      verify: (cubit) {
        expect(cubit.state.status, HomeStatus.loaded);
        expect(cubit.state.hasNewNotification, isTrue);
        expect(cubit.state.user, user);
      },
    );

    blocTest<HomeCubit, HomeState>(
      'old notification is not flagged and can be marked seen',
      setUp: () => when(() => fetch()).thenAnswer(
        (_) async => const Success(HomeDashboard(latestNotificationId: 3)),
      ),
      build: build,
      act: (cubit) async {
        await cubit.load();
        cubit.markNotificationsSeen();
      },
      verify: (cubit) => expect(cubit.state.hasNewNotification, isFalse),
    );

    blocTest<HomeCubit, HomeState>(
      'suspended account is exposed through the failure',
      setUp: () => when(() => fetch()).thenAnswer(
        (_) async => const FailureResult(AccountSuspendedFailure()),
      ),
      build: build,
      act: (cubit) => cubit.load(),
      verify: (cubit) {
        expect(cubit.state.status, HomeStatus.failure);
        expect(cubit.state.isUserSuspended, isTrue);
      },
    );

    test('featured advisors are capped at three', () {
      final many = List.generate(
        5,
        (i) => Consultant(id: i, name: 'c$i', image: ''),
      );
      final state = HomeState(consultants: many);
      expect(state.featuredConsultants.length, 3);
      expect(state.hasMoreAdvisors, isTrue);
    });
  });
}
