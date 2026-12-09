import 'package:dio/dio.dart';
import 'package:naseh_digital/core/network/api_client.dart';
import 'package:naseh_digital/core/network/api_response.dart';
import 'package:naseh_digital/core/network/endpoints.dart';
import 'package:naseh_digital/features/consultations/data/mappers/consultation_mapper.dart';
import 'package:naseh_digital/features/consultations/domain/entities/category.dart';
import 'package:naseh_digital/features/consultations/domain/entities/chat_reply.dart';
import 'package:naseh_digital/features/consultations/domain/entities/consultation.dart';

abstract class ConsultationRemoteDataSource {
  Future<List<Category>> getCategories();

  Future<List<Consultation>> getUserConsultations(int userId);

  Future<List<ChatReply>> getReplies(int consultationId);

  Future<void> markRepliesRead(int consultationId);

  Future<void> sendReply(NewReply reply);

  Future<void> setFavorite({
    required int consultationId,
    required int userId,
    required bool isFavorite,
  });

  Future<int> submitReview({
    required int consultationId,
    required int userId,
    required int rating,
  });

  Future<void> createConsultation(NewConsultation consultation);
}

class ConsultationRemoteDataSourceImpl implements ConsultationRemoteDataSource {
  ConsultationRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  /// The backend answers `{"categories": [...]}`.
  @override
  Future<List<Category>> getCategories() async {
    final data = await _client.get(ApiEndpoints.categories);
    return ensureJsonListAt(data, 'categories')
        .map(ConsultationMapper.categoryFromJson)
        .toList();
  }

  @override
  Future<List<Consultation>> getUserConsultations(int userId) async {
    final data = await _client.post(
      ApiEndpoints.userQuestions,
      data: {'usr_id': userId},
    );
    return ensureJsonList(data)
        .map(ConsultationMapper.consultationFromJson)
        .toList();
  }

  @override
  Future<List<ChatReply>> getReplies(int consultationId) async {
    final data = await _client.post(
      ApiEndpoints.questionResponses,
      data: {'qst_id': consultationId},
    );
    return ensureJsonList(data).map(ConsultationMapper.replyFromJson).toList();
  }

  @override
  Future<void> markRepliesRead(int consultationId) async {
    await _client.post(
      ApiEndpoints.readQuestionResponses,
      data: {'qst_id': consultationId, 'rsp_type': 1},
    );
  }

  @override
  Future<void> sendReply(NewReply reply) async {
    final form = await _buildReplyForm(reply);
    await _client.post(ApiEndpoints.newResponse, data: form);
  }

  @override
  Future<void> setFavorite({
    required int consultationId,
    required int userId,
    required bool isFavorite,
  }) async {
    final data = await _client.post(
      ApiEndpoints.favoriteQuestion,
      data: {'qst_id': consultationId, 'usr_id': userId, 'fav': isFavorite},
    );
    ensureApiSuccess(data);
  }

  @override
  Future<int> submitReview({
    required int consultationId,
    required int userId,
    required int rating,
  }) async {
    final data = await _client.post(
      ApiEndpoints.newReview,
      data: {
        'rvw_id': 0,
        'rvw_name': '',
        'rvw_usr': userId,
        'rvw_question': consultationId,
        'rvw_rating': rating,
        'rvw_note': '',
        'rv_datetime': '',
      },
    );
    final review = ensureApiSuccess(data)['review'];
    return review is Map ? int.tryParse('${review['rvw_rating']}') ?? rating : rating;
  }

  @override
  Future<void> createConsultation(NewConsultation consultation) async {
    final form = await _buildConsultationForm(consultation);
    ensureApiSuccess(await _client.post(ApiEndpoints.newQuestion, data: form));
  }

  Future<FormData> _buildReplyForm(NewReply reply) async {
    final fields = <String, dynamic>{
      'rsp_id': 0,
      'rsp_txt': reply.text,
      'rsp_user': reply.userId,
      'rsp_qustion': reply.consultationId,
      'rsp_conslt': reply.consultantId,
      'rsp_type': 0,
    };
    final hasImages = reply.imageFilePaths.isNotEmpty;
    final hasVoice =
        reply.voiceFilePath != null && reply.voiceFilePath!.isNotEmpty;

    if (hasImages) {
      fields['rsp_img[]'] = await _toMultipart(reply.imageFilePaths);
    } else {
      fields['rsp_img'] = '';
    }

    if (hasVoice) {
      final voicePath = reply.voiceFilePath!;
      fields['rsp_voice'] = await MultipartFile.fromFile(
        voicePath,
        filename: voicePath.split(RegExp(r'[\\/]')).last,
      );
    } else {
      fields['rsp_voice'] = '';
    }

    if (!hasImages && !hasVoice) {
      fields['rsp_read'] = 0;
    }

    return FormData.fromMap(fields);
  }

  Future<FormData> _buildConsultationForm(NewConsultation c) async {
    final fields = <String, dynamic>{
      'qst_id': 0,
      'qst_title': c.title,
      'qst_content': c.content,
      'qst_cat': c.categoryId,
      'qst_project': 0,
      'qst_user': c.userId,
      'qst_required_img': 0,
      'qst_close': 0,
      'qst_reject': 0,
      'qst_consultant': c.consultantId,
    };
    if (c.imageFilePaths.isEmpty) {
      fields['qst_img'] = '';
    } else {
      fields['qst_img[]'] = await _toMultipart(c.imageFilePaths);
    }
    return FormData.fromMap(fields);
  }

  Future<List<MultipartFile>> _toMultipart(List<String> paths) {
    return Future.wait(
      paths.map(
        (path) => MultipartFile.fromFile(
          path,
          filename: path.split(RegExp(r'[\\/]')).last,
        ),
      ),
    );
  }
}
