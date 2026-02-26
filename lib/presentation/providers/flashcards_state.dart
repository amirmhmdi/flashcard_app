import '../../domain/entities/flashcard.dart';

class FlashcardsState {
  final bool isLoading;
  final List<Flashcard> allCards;
  final String? error;

  FlashcardsState({
    this.isLoading = false,
    this.allCards = const [],
    this.error,
  });

  List<Flashcard> get dueCards {
    final now = DateTime.now();
    return allCards.where((card) => card.nextReviewDate.isBefore(now)).toList();
  }

  FlashcardsState copyWith({
    bool? isLoading,
    List<Flashcard>? allCards,
    String? error,
  }) {
    return FlashcardsState(
      isLoading: isLoading ?? this.isLoading,
      allCards: allCards ?? this.allCards,
      error: error ?? this.error,
    );
  }
}
