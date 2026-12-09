import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:naseh_digital/core/error/app_exception.dart';
import 'package:naseh_digital/core/network/api_client.dart';
import 'package:naseh_digital/core/network/endpoints.dart';
import 'package:naseh_digital/features/advisors/domain/entities/consultant.dart';
import 'package:naseh_digital/features/consultations/data/datasources/consultation_remote_datasource.dart';
import 'package:naseh_digital/features/consultations/data/mappers/consultation_mapper.dart';
import 'package:naseh_digital/features/consultations/domain/entities/category.dart';
import 'package:naseh_digital/features/consultations/domain/entities/chat_reply.dart';

class _MockApiClient extends Mock implements ApiClient {}

void main() {
  late _MockApiClient client;
  late ConsultationRemoteDataSourceImpl dataSource;

  setUp(() {
    client = _MockApiClient();
    dataSource = ConsultationRemoteDataSourceImpl(client);
  });

  void stubCategories(dynamic response) {
    when(() => client.get(ApiEndpoints.categories))
        .thenAnswer((_) async => response);
  }

  group('when loading categories', () {
    group('given the server wraps them in a "categories" envelope', () {
      test('should parse every category and its linked consultants', () async {
        stubCategories({
          'categories': [
            {
              'cat_no': 1,
              'cat_name': 'تسويقية',
              'cat_dscr': '',
              'group_id': 1,
              'consultants': [
                {
                  'cnslt_id': 1,
                  'cnslt_name': 'محمد عمر البان',
                  'cnslt_image': 'img1.jpg',
                  'cnslt_specialization': 'مدرب واستشاري في ريادة الأعمال',
                  'cnslt_experience_year': 16,
                },
              ],
            },
            {'cat_no': 2, 'cat_name': 'مالية', 'cat_dscr': null},
          ],
        });

        final result = await dataSource.getCategories();

        expect(result, const [
          Category(
            id: 1,
            name: 'تسويقية',
            description: '',
            groupId: 1,
            consultants: [
              Consultant(
                id: 1,
                name: 'محمد عمر البان',
                image: 'img1.jpg',
                specialization: 'مدرب واستشاري في ريادة الأعمال',
                experienceYears: '16',
              ),
            ],
          ),
          Category(id: 2, name: 'مالية', description: ''),
        ]);
      });
    });

    group('given the server returns a bare list', () {
      test('should still parse the categories', () async {
        stubCategories([
          {'cat_no': 3, 'cat_name': 'فنية', 'cat_dscr': ''},
        ]);

        final result = await dataSource.getCategories();

        expect(result.single.id, 3);
      });
    });

    group('given the envelope has no "categories" list', () {
      test('should throw a ParseException', () {
        stubCategories({'status': 0});

        expect(dataSource.getCategories, throwsA(isA<ParseException>()));
      });
    });
  });

  group('when sending a voice reply', () {
    test('should attach rsp_voice as a MultipartFile', () async {
      final tempDir = await Directory.systemTemp.createTemp('voice_test_');
      addTearDown(() => tempDir.delete(recursive: true));
      final voiceFile = File('${tempDir.path}${Platform.pathSeparator}note.m4a');
      await voiceFile.writeAsBytes([1, 2, 3, 4]);

      FormData? capturedForm;
      when(
        () => client.post(ApiEndpoints.newResponse, data: any(named: 'data')),
      ).thenAnswer((invocation) async {
        capturedForm = invocation.namedArguments[#data] as FormData?;
        return {'status': 1};
      });

      await dataSource.sendReply(
        NewReply(
          consultationId: 10,
          consultantId: 2,
          userId: 7,
          text: '',
          voiceFilePath: voiceFile.path,
        ),
      );

      expect(capturedForm, isNotNull);
      final voiceEntry = capturedForm!.files.where((e) => e.key == 'rsp_voice');
      expect(voiceEntry, hasLength(1));
      expect(voiceEntry.single.value.filename, 'note.m4a');
    });

    test('should parse rsp_voice in ConsultationMapper.replyFromJson', () {
      final reply = ConsultationMapper.replyFromJson({
        'rsp_id': 42,
        'rsp_txt': '',
        'rsp_user': 7,
        'rsp_qustion': 10,
        'rsp_conslt': 2,
        'rsp_img': '',
        'rsp_voice': 'voice_123.m4a',
        'rsp_type': 0,
        'rsp_datetime': '2026-12-08 01:00:00',
      });

      expect(reply.voicePath, 'voice_123.m4a');
      expect(reply.hasVoice, isTrue);
    });
  });

  group('when creating a consultation', () {
    test('should send qst_consultant from NewConsultation.consultantId',
        () async {
      FormData? capturedForm;
      when(
        () => client.post(ApiEndpoints.newQuestion, data: any(named: 'data')),
      ).thenAnswer((invocation) async {
        capturedForm = invocation.namedArguments[#data] as FormData?;
        return {'status': 1};
      });

      await dataSource.createConsultation(
        const NewConsultation(
          userId: 7,
          categoryId: 2,
          title: 'سؤال',
          content: 'تفاصيل',
          consultantId: 9,
        ),
      );

      expect(capturedForm, isNotNull);
      final fields = Map<String, String>.fromEntries(capturedForm!.fields);
      expect(fields['qst_consultant'], '9');
      expect(fields['qst_cat'], '2');
    });
  });
}
