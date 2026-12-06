import 'package:naseh_digital/features/consultations/domain/entities/consultation.dart';

enum ChatFilter { all, unread, favorites }

/// Strategy deciding which consultations a list filter shows.
abstract class ChatFilterStrategy {
  const ChatFilterStrategy();

  List<Consultation> apply(List<Consultation> all);

  static ChatFilterStrategy of(ChatFilter filter) {
    return switch (filter) {
      ChatFilter.all => const AllChatsFilter(),
      ChatFilter.unread => const UnreadChatsFilter(),
      ChatFilter.favorites => const FavoriteChatsFilter(),
    };
  }
}

class AllChatsFilter extends ChatFilterStrategy {
  const AllChatsFilter();

  @override
  List<Consultation> apply(List<Consultation> all) => all;
}

class UnreadChatsFilter extends ChatFilterStrategy {
  const UnreadChatsFilter();

  @override
  List<Consultation> apply(List<Consultation> all) =>
      all.where((c) => c.hasUnread).toList();
}

class FavoriteChatsFilter extends ChatFilterStrategy {
  const FavoriteChatsFilter();

  @override
  List<Consultation> apply(List<Consultation> all) =>
      all.where((c) => c.isFavorite).toList();
}
