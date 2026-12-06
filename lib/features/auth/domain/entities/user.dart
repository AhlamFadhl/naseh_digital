import 'package:equatable/equatable.dart';
import 'package:naseh_digital/features/auth/domain/entities/project_info.dart';

class User extends Equatable {
  const User({
    required this.id,
    required this.name,
    required this.email,
    this.phone = '',
    this.type = 0,
    this.isSuspended = false,
    this.provider = 'platform',
    this.evaluationResult,
    this.questionCount = 0,
    this.project = const ProjectInfo(),
  });

  final int id;
  final String name;
  final String email;
  final String phone;
  final int type;
  final bool isSuspended;
  final String provider;
  final double? evaluationResult;
  final int questionCount;
  final ProjectInfo project;

  bool get hasCompletedEvaluation => evaluationResult != null;

  User copyWith({
    String? name,
    String? email,
    String? phone,
    int? type,
    bool? isSuspended,
    String? provider,
    double? evaluationResult,
    int? questionCount,
    ProjectInfo? project,
  }) {
    return User(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      type: type ?? this.type,
      isSuspended: isSuspended ?? this.isSuspended,
      provider: provider ?? this.provider,
      evaluationResult: evaluationResult ?? this.evaluationResult,
      questionCount: questionCount ?? this.questionCount,
      project: project ?? this.project,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        phone,
        type,
        isSuspended,
        provider,
        evaluationResult,
        questionCount,
        project,
      ];
}
