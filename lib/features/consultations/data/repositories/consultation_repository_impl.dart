import 'package:naseh_digital/core/error/failure_mapper.dart';
import 'package:naseh_digital/core/result/repository_guard.dart';
import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/features/consultations/data/datasources/consultation_remote_datasource.dart';
import 'package:naseh_digital/features/consultations/domain/entities/category.dart';
import 'package:naseh_digital/features/consultations/domain/entities/chat_reply.dart';
import 'package:naseh_digital/features/consultations/domain/entities/consultation.dart';
import 'package:naseh_digital/features/consultations/domain/repositories/consultation_repository.dart';

class ConsultationRepositoryImpl
    with RepositoryGuard
    implements ConsultationRepository {
  ConsultationRepositoryImpl({
    required ConsultationRemoteDataSource remote,
    this.failureMapper = const FailureMapper(),
  }) : _remote = remote;

  final ConsultationRemoteDataSource _remote;
  @override
  final FailureMapper failureMapper;

  @override
  Future<Result<List<Category>>> getCategories() =>
      guard(_remote.getCategories);

  @override
  Future<Result<List<Consultation>>> getUserConsultations(int userId) =>
      guard(() => _remote.getUserConsultations(userId));

  @override
  Future<Result<List<ChatReply>>> getReplies(int consultationId) =>
      guard(() => _remote.getReplies(consultationId));

  @override
  Future<Result<void>> markRepliesRead(int consultationId) =>
      guardVoid(() => _remote.markRepliesRead(consultationId));

  @override
  Future<Result<void>> sendReply(NewReply reply) =>
      guardVoid(() => _remote.sendReply(reply));

  @override
  Future<Result<void>> setFavorite({
    required int consultationId,
    required int userId,
    required bool isFavorite,
  }) {
    return guardVoid(
      () => _remote.setFavorite(
        consultationId: consultationId,
        userId: userId,
        isFavorite: isFavorite,
      ),
    );
  }

  @override
  Future<Result<int>> submitReview({
    required int consultationId,
    required int userId,
    required int rating,
  }) {
    return guard(
      () => _remote.submitReview(
        consultationId: consultationId,
        userId: userId,
        rating: rating,
      ),
    );
  }

  @override
  Future<Result<void>> createConsultation(NewConsultation consultation) =>
      guardVoid(() => _remote.createConsultation(consultation));
}
