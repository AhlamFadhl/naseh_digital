import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:naseh_digital/features/advisors/domain/entities/consultant.dart';
import 'package:naseh_digital/features/advisors/domain/usecases/filter_consultants_usecase.dart';
import 'package:naseh_digital/features/advisors/presentation/cubits/advisors_state.dart';

class AdvisorsCubit extends Cubit<AdvisorsState> {
  AdvisorsCubit({
    required List<Consultant> consultants,
    FilterConsultantsUseCase filter = const FilterConsultantsUseCase(),
  })  : _filter = filter,
        super(AdvisorsState(all: consultants, visible: consultants));

  final FilterConsultantsUseCase _filter;

  void search(String query) {
    emit(AdvisorsState(all: state.all, visible: _filter(state.all, query)));
  }
}
