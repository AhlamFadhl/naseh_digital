import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:naseh_digital/app/router/route_names.dart';
import 'package:naseh_digital/core/di/injection_container.dart';
import 'package:naseh_digital/core/network/app_config.dart';
import 'package:naseh_digital/features/advisors/domain/entities/consultant.dart';
import 'package:naseh_digital/features/consultations/domain/entities/category.dart';
import 'package:naseh_digital/features/consultations/presentation/pages/ask_consultation_page.dart';
import 'package:naseh_digital/features/consultations/presentation/pages/category_consultants_page.dart';

void main() {
  setUp(() async {
    await sl.reset();
    sl.registerSingleton<AppConfig>(AppConfig.defaults());
  });

  tearDown(() async {
    await sl.reset();
  });

  const consultant = Consultant(
    id: 1,
    name: 'محمد عمر البان',
    image: '',
    specialization: 'مدرب واستشاري في ريادة الأعمال',
    experienceYears: '16',
  );

  const category = Category(
    id: 1,
    name: 'تسويقية',
    groupId: 1,
    consultants: [consultant],
  );

  Future<void> pumpPage(
    WidgetTester tester, {
    void Function(AskConsultationArgs?)? onAskOpened,
    void Function(Consultant?)? onProfileOpened,
  }) {
    final router = GoRouter(
      initialLocation: '/select',
      routes: [
        GoRoute(
          path: '/select',
          builder: (_, __) => const CategoryConsultantsPage(category: category),
        ),
        GoRoute(
          path: '/${RouteNames.askConsultation}',
          name: RouteNames.askConsultation,
          builder: (_, state) {
            final args = state.extra as AskConsultationArgs?;
            onAskOpened?.call(args);
            return Scaffold(
              body: Text('ask-${args?.consultant?.id ?? 0}'),
            );
          },
        ),
        GoRoute(
          path: '/${RouteNames.advisorDetails}',
          name: RouteNames.advisorDetails,
          builder: (_, state) {
            final extra = state.extra as Consultant?;
            onProfileOpened?.call(extra);
            return Scaffold(
              body: Text('profile-${extra?.id ?? 0}'),
            );
          },
        ),
      ],
    );
    addTearDown(router.dispose);
    return tester.pumpWidget(MaterialApp.router(routerConfig: router));
  }

  group('CategoryConsultantsPage', () {
    testWidgets('shows linked consultants and forwards selected consultant',
        (tester) async {
      AskConsultationArgs? captured;
      await pumpPage(tester, onAskOpened: (a) => captured = a);
      await tester.pump();

      expect(find.text('محمد عمر البان'), findsOneWidget);
      expect(find.text('مدرب واستشاري في ريادة الأعمال'), findsOneWidget);
      expect(find.text('16 سنوات خبرة'), findsOneWidget);

      await tester.tap(find.text('محمد عمر البان'));
      await tester.pumpAndSettle();

      expect(find.text('ask-1'), findsOneWidget);
      expect(captured?.category, category);
      expect(captured?.consultant, consultant);
    });

    testWidgets('allows choosing any available consultant', (tester) async {
      AskConsultationArgs? captured;
      await pumpPage(tester, onAskOpened: (a) => captured = a);
      await tester.pump();

      await tester.tap(find.text('أي مستشار متاح'));
      await tester.pumpAndSettle();

      expect(find.text('ask-0'), findsOneWidget);
      expect(captured?.category, category);
      expect(captured?.consultant, isNull);
    });

    testWidgets('opens advisor details profile when tapping view profile',
        (tester) async {
      Consultant? openedProfile;
      await pumpPage(tester, onProfileOpened: (c) => openedProfile = c);
      await tester.pump();

      await tester.tap(find.text('عرض الملف الشخصي'));
      await tester.pumpAndSettle();

      expect(find.text('profile-1'), findsOneWidget);
      expect(openedProfile, consultant);
    });
  });
}
