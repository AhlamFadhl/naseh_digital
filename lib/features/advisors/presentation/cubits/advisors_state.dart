import 'package:equatable/equatable.dart';
import 'package:naseh_digital/features/advisors/domain/entities/consultant.dart';

class AdvisorsState extends Equatable {
  const AdvisorsState({this.all = const [], this.visible = const []});

  final List<Consultant> all;
  final List<Consultant> visible;

  @override
  List<Object?> get props => [all, visible];
}
