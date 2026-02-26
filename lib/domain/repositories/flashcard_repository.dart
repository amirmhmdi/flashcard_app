import '../entities/flashcard.dart';

abstract class FlashcardRepository {
  Future<List<Flashcard>> getFlashcards();
  Future<void> addFlashcard(Flashcard card);
  Future<void> updateFlashcard(Flashcard card);
  Future<void> deleteFlashcard(String id);
}
