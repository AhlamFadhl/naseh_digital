import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:naseh_digital/features/consultations/domain/strategies/chat_filter_strategy.dart';
import 'package:naseh_digital/features/consultations/domain/usecases/get_user_consultations_usecase.dart';
import 'package:naseh_digital/features/consultations/presentation/cubits/chats_list_state.dart';

class ChatsListCubit extends Cubit<ChatsListState> {
  ChatsListCubit({required GetUserConsultationsUseCase getConsultations})
      : _getConsultations = getConsultations,
        super(const ChatsListState());

  final GetUserConsultationsUseCase _getConsultations;

  /// Initial load: shows the loading indicator.
  Future<void> load() {
    emit(state.copyWith(status: ChatsListStatus.loading));
    return refresh();
  }

  /// Reloads without the loading indicator (e.g. after leaving a chat).
  Future<void> refresh() async {
    final result = await _getConsultations();
    emit(result.fold(
      onSuccess: (list) =>
          state.copyWith(status: ChatsListStatus.loaded, all: list),
      onFailure: (failure) =>
          state.copyWith(status: ChatsListStatus.failure, failure: failure),
    ));
  }

  void selectFilter(ChatFilter filter) {
    emit(state.copyWith(filter: filter));
  }
}
