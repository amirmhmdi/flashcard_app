import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/flashcard.dart';
import 'providers.dart';
import 'flashcards_state.dart';

class FlashcardsNotifier extends Notifier<FlashcardsState> {
  @override
  FlashcardsState build() {
    Future.microtask(() => loadCards());
    return FlashcardsState(isLoading: true);
  }

  Future<void> loadCards() async {
    state = state.copyWith(isLoading: true);
    try {
      final repository = ref.read(flashcardRepositoryProvider);
      final cards = await repository.getFlashcards();
      state = state.copyWith(isLoading: false, allCards: cards);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> addCard(String word, String meaning) async {
    final repository = ref.read(flashcardRepositoryProvider);
    final newCard = Flashcard(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      word: word,
      meaning: meaning,
    );
    await repository.addFlashcard(newCard);
    await loadCards();
  }

  Future<void> reviewCard(Flashcard card, bool isCorrect) async {
    final reviewUseCase = ref.read(reviewFlashcardUseCaseProvider);
    await reviewUseCase(card, isCorrect);
    await loadCards();
  }
  
  Future<void> deleteCard(String id) async {
    final repository = ref.read(flashcardRepositoryProvider);
    await repository.deleteFlashcard(id);
    await loadCards();
  }
}
