import 'package:flutter_test/flutter_test.dart';
import 'package:flashcard_app/domain/entities/flashcard.dart';
import 'package:flashcard_app/domain/usecases/review_flashcard.dart';
import 'package:flashcard_app/domain/repositories/flashcard_repository.dart';

class MockFlashcardRepository implements FlashcardRepository {
  Flashcard? lastUpdatedCard;
  
  @override
  Future<void> addFlashcard(Flashcard card) async {}

  @override
  Future<void> deleteFlashcard(String id) async {}

  @override
  Future<List<Flashcard>> getFlashcards() async => [];

  @override
  Future<void> updateFlashcard(Flashcard card) async {
    lastUpdatedCard = card;
  }
}

void main() {
  group('ReviewFlashcardUseCase', () {
    test('Correct answer moves to next box (2) and increases interval to 3 days', () async {
      final repo = MockFlashcardRepository();
      final usecase = ReviewFlashcardUseCase(repo);
      final card = Flashcard(id: '1', word: 'A', meaning: 'B', boxNumber: 1);
      
      await usecase(card, true);
      
      expect(repo.lastUpdatedCard!.boxNumber, 2);
      final hours = repo.lastUpdatedCard!.nextReviewDate.difference(DateTime.now()).inHours;
      expect(hours, inInclusiveRange(71, 73)); // ~72 hours = 3 days
    });

    test('Correct answer cap at box 5 with 30 days', () async {
      final repo = MockFlashcardRepository();
      final usecase = ReviewFlashcardUseCase(repo);
      final card = Flashcard(id: '1', word: 'A', meaning: 'B', boxNumber: 5);
      
      await usecase(card, true);
      
      expect(repo.lastUpdatedCard!.boxNumber, 5); // Stays at 5
      final hours = repo.lastUpdatedCard!.nextReviewDate.difference(DateTime.now()).inHours;
      expect(hours, inInclusiveRange(719, 721)); // ~720 hours = 30 days
    });

    test('Wrong answer resets to box 1 (1 day)', () async {
      final repo = MockFlashcardRepository();
      final usecase = ReviewFlashcardUseCase(repo);
      final card = Flashcard(id: '1', word: 'A', meaning: 'B', boxNumber: 4);
      
      await usecase(card, false);
      
      expect(repo.lastUpdatedCard!.boxNumber, 1);
      final hours = repo.lastUpdatedCard!.nextReviewDate.difference(DateTime.now()).inHours;
      expect(hours, inInclusiveRange(23, 25)); // ~24 hours = 1 day
    });
  });
}
