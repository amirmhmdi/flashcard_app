import 'package:flutter/foundation.dart';
import '../../domain/entities/flashcard.dart';
import '../../domain/repositories/flashcard_repository.dart';
import '../../domain/usecases/review_flashcard.dart';
import 'flashcards_state.dart';

class FlashcardsNotifier extends ChangeNotifier {
  final FlashcardRepository _repository;
  final ReviewFlashcardUseCase _reviewUseCase;
  FlashcardsState _state = FlashcardsState(isLoading: true);

  FlashcardsNotifier({
    required FlashcardRepository repository,
    required ReviewFlashcardUseCase reviewUseCase,
  }) : _repository = repository,
       _reviewUseCase = reviewUseCase {
    Future.microtask(loadCards);
  }

  FlashcardsState get state => _state;

  Future<void> loadCards() async {
    _state = _state.copyWith(isLoading: true);
    notifyListeners();
    try {
      final cards = await _repository.getFlashcards();
      _state = _state.copyWith(isLoading: false, allCards: cards);
    } catch (e) {
      _state = _state.copyWith(isLoading: false, error: e.toString());
    }
    notifyListeners();
  }

  Future<void> addCard(String word, String meaning) async {
    final newCard = Flashcard(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      word: word,
      meaning: meaning,
    );
    await _repository.addFlashcard(newCard);
    await loadCards();
  }

  Future<void> reviewCard(Flashcard card, bool isCorrect) async {
    await _reviewUseCase(card, isCorrect);
    await loadCards();
  }

  Future<void> deleteCard(String id) async {
    await _repository.deleteFlashcard(id);
    await loadCards();
  }
}
