import '../entities/flashcard.dart';
import '../repositories/flashcard_repository.dart';

class ReviewFlashcardUseCase {
  final FlashcardRepository repository;

  ReviewFlashcardUseCase(this.repository);

  Future<void> call(Flashcard card, bool isCorrect) async {
    int newBoxNumber = card.boxNumber;
    
    if (isCorrect) {
      if (newBoxNumber < 5) {
        newBoxNumber++;
      }
    } else {
      newBoxNumber = 1;
    }

    int daysToAdd = 1;
    switch (newBoxNumber) {
      case 1: daysToAdd = 1; break;
      case 2: daysToAdd = 3; break;
      case 3: daysToAdd = 7; break;
      case 4: daysToAdd = 15; break;
      case 5: daysToAdd = 30; break;
    }

    final newNextReviewDate = DateTime.now().add(Duration(days: daysToAdd));

    final updatedCard = card.copyWith(
      boxNumber: newBoxNumber,
      nextReviewDate: newNextReviewDate,
    );

    await repository.updateFlashcard(updatedCard);
  }
}
