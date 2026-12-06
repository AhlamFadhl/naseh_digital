import 'package:equatable/equatable.dart';
import 'package:naseh_digital/core/error/app_failure.dart';
import 'package:naseh_digital/features/consultations/domain/entities/consultation.dart';
import 'package:naseh_digital/features/consultations/domain/strategies/chat_filter_strategy.dart';

enum ChatsListStatus { loading, loaded, failure }

class ChatsListState extends Equatable {
  const ChatsListState({
    this.status = ChatsListStatus.loading,
    this.all = const [],
    this.filter = ChatFilter.all,
    this.failure,
  });

  final ChatsListStatus status;
  final List<Consultation> all;
  final ChatFilter filter;
  final AppFailure? failure;

  List<Consultation> get visible => ChatFilterStrategy.of(filter).apply(all);

  int get unreadCount =>
      const UnreadChatsFilter().apply(all).length;

  ChatsListState copyWith({
    ChatsListStatus? status,
    List<Consultation>? all,
    ChatFilter? filter,
    AppFailure? failure,
  }) {
    return ChatsListState(
      status: status ?? this.status,
      all: all ?? this.all,
      filter: filter ?? this.filter,
      failure: failure,
    );
  }

  @override
  List<Object?> get props => [status, all, filter, failure];
}
