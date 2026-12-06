import 'package:equatable/equatable.dart';
import 'package:naseh_digital/core/error/app_failure.dart';

enum SubmitStatus { idle, submitting, success, failure }

/// State of a simple "submit a form" cubit.
class SubmitState extends Equatable {
  const SubmitState({this.status = SubmitStatus.idle, this.failure});

  final SubmitStatus status;
  final AppFailure? failure;

  bool get isSubmitting => status == SubmitStatus.submitting;

  @override
  List<Object?> get props => [status, failure];
}
