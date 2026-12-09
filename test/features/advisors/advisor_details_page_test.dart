import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naseh_digital/core/di/injection_container.dart';
import 'package:naseh_digital/core/network/app_config.dart';
import 'package:naseh_digital/features/advisors/domain/entities/consultant.dart';
import 'package:naseh_digital/features/advisors/presentation/pages/advisor_details_page.dart';
import 'package:naseh_digital/features/consultations/domain/entities/category.dart';

void main() {
  setUp(() async {
    await sl.reset();
    sl.registerSingleton<AppConfig>(AppConfig.defaults());
  });

  tearDown(() async {
    await sl.reset();
  });

  group('AdvisorDetailsPage', () {
    testWidgets('displays linked consultant categories when present',
        (tester) async {
      const consultant = Consultant(
        id: 1,
        name: 'محمد عمر البان',
        image: '',
        specialization: 'مدرب واستشاري في ريادة الأعمال',
        description: 'نبذة مختصرة',
        experienceYears: '16',
        rating: 4.7,
        consultationCount: 332,
        categories: [
          Category(id: 1, name: 'تسويقية'),
          Category(id: 2, name: 'مالية'),
        ],
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: AdvisorDetailsPage(consultant: consultant),
        ),
      );
      await tester.pump();

      expect(find.text('مجالات الاستشارة'), findsOneWidget);
      expect(find.text('تسويقية'), findsOneWidget);
      expect(find.text('مالية'), findsOneWidget);
    });

    testWidgets('hides categories section when consultant has no categories',
        (tester) async {
      const consultant = Consultant(
        id: 2,
        name: 'سارة',
        image: '',
        description: 'نبذة',
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: AdvisorDetailsPage(consultant: consultant),
        ),
      );
      await tester.pump();

      expect(find.text('مجالات الاستشارة'), findsNothing);
    });
  });
}
