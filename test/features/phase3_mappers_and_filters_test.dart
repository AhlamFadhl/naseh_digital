import 'package:flutter_test/flutter_test.dart';
import 'package:naseh_digital/features/advisors/data/mappers/consultant_mapper.dart';
import 'package:naseh_digital/features/advisors/domain/entities/consultant.dart';
import 'package:naseh_digital/features/advisors/domain/usecases/filter_consultants_usecase.dart';
import 'package:naseh_digital/features/consultations/data/mappers/consultation_mapper.dart';
import 'package:naseh_digital/features/consultations/domain/entities/consultation.dart';
import 'package:naseh_digital/features/consultations/domain/strategies/chat_filter_strategy.dart';

const _consultantJson = <String, dynamic>{
  'cnslt_id': 3,
  'cnslt_name': 'Dr Sara',
  'cnslt_image': 'sara.png',
  'cnslt_specialization': 'Finance',
  'cnslt_qualifications': 'MBA*CPA',
  'cnslt_description': 'bio',
  'conslt_experience_year': 7,
  'cnslt_rate': '4.5',
  'cnslt_count': 12,
};

Map<String, dynamic> _questionJson({Object? reviews = false, int? cnslt}) => {
      'qst_id': 10,
      'qst_title': 'T',
      'qst_content': 'C',
      'qst_cat': 2,
      'qst_user': 5,
      'qst_consultant': cnslt ?? 0,
      'qst_img': 'a.png,b.png',
      'qst_datetime': '2024-01-01 10:00:00',
      'qst_close': 1,
      'cat_name': 'مالية',
      'rsp_count': 2,
      'last_date': null,
      'fav': 1,
      'reviews': reviews,
      if (cnslt != null) ..._consultantJson,
    };

void main() {
  group('ConsultantMapper', () {
    test('maps backend keys and splits qualifications', () {
      final c = ConsultantMapper.fromJson(_consultantJson);
      expect(c.id, 3);
      expect(c.rating, 4.5);
      expect(c.consultationCount, 12);
      expect(c.experienceYears, '7');
      expect(c.qualifications, ['MBA', 'CPA']);
    });

    test('handles missing rating and qualifications', () {
      final c = ConsultantMapper.fromJson({
        ..._consultantJson,
        'cnslt_rate': null,
        'cnslt_count': null,
        'cnslt_qualifications': '',
      });
      expect(c.rating, 0);
      expect(c.consultationCount, 0);
      expect(c.qualifications, isEmpty);
    });
  });

  group('ConsultationMapper', () {
    test('maps category group_id from int, string, or null', () {
      final fromInt = ConsultationMapper.categoryFromJson({
        'cat_no': 5,
        'cat_name': 'قانونية',
        'cat_dscr': '',
        'group_id': 6,
      });
      final fromString = ConsultationMapper.categoryFromJson({
        'cat_no': 7,
        'cat_name': 'تمويلية',
        'cat_dscr': null,
        'group_id': '3',
      });
      final missing = ConsultationMapper.categoryFromJson({
        'cat_no': 9,
        'cat_name': 'أخرى',
      });

      expect(fromInt.id, 5);
      expect(fromInt.groupId, 6);
      expect(fromString.groupId, 3);
      expect(missing.groupId, isNull);
    });

    test('maps a question without consultant or review', () {
      final c = ConsultationMapper.consultationFromJson(_questionJson());
      expect(c.id, 10);
      expect(c.isClosed, isTrue);
      expect(c.isFavorite, isTrue);
      expect(c.unreadCount, 2);
      expect(c.consultant, isNull);
      expect(c.rating, isNull);
    });

    test('maps consultant and review when present', () {
      final c = ConsultationMapper.consultationFromJson(
        _questionJson(reviews: {'rvw_rating': '4'}, cnslt: 3),
      );
      expect(c.consultant?.name, 'Dr Sara');
      expect(c.rating, 4);
      expect(c.isReviewed, isTrue);
    });

    test('maps replies with image list and sender', () {
      final reply = ConsultationMapper.replyFromJson({
        'rsp_id': 1,
        'rsp_txt': 'hi',
        'rsp_img': 'x.png,y.png',
        'rsp_user': 5,
        'rsp_qustion': 10,
        'rsp_conslt': 3,
        'rsp_type': 1,
        'rsp_datetime': '2024-01-01',
      });
      expect(reply.imagePaths, ['x.png', 'y.png']);
      expect(reply.isFromConsultant, isTrue);
    });
  });

  group('FilterConsultantsUseCase', () {
    const filter = FilterConsultantsUseCase();
    const all = [
      Consultant(id: 1, name: 'Ali Hassan', image: ''),
      Consultant(id: 2, name: 'Sara', image: ''),
    ];

    test('empty query returns everything', () {
      expect(filter(all, '  '), all);
    });

    test('filters by name', () {
      expect(filter(all, 'Sara').map((c) => c.id), [2]);
      expect(filter(all, 'zzz'), isEmpty);
    });
  });

  group('ChatFilterStrategy', () {
    const items = [
      Consultation(id: 1, title: 'a', content: '', categoryId: 1),
      Consultation(
        id: 2,
        title: 'b',
        content: '',
        categoryId: 1,
        unreadCount: 3,
      ),
      Consultation(
        id: 3,
        title: 'c',
        content: '',
        categoryId: 1,
        isFavorite: true,
      ),
    ];

    List<int> ids(ChatFilter f) =>
        ChatFilterStrategy.of(f).apply(items).map((c) => c.id).toList();

    test('all', () => expect(ids(ChatFilter.all), [1, 2, 3]));
    test('unread', () => expect(ids(ChatFilter.unread), [2]));
    test('favorites', () => expect(ids(ChatFilter.favorites), [3]));
  });
}
