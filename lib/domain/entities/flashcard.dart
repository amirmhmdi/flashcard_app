class Flashcard {
  final String id;
  final String word;
  final String meaning;
  final int boxNumber;
  final DateTime nextReviewDate;

  Flashcard({
    required this.id,
    required this.word,
    required this.meaning,
    this.boxNumber = 1,
    DateTime? nextReviewDate,
  }) : nextReviewDate = nextReviewDate ?? DateTime.now();

  Flashcard copyWith({
    String? id,
    String? word,
    String? meaning,
    int? boxNumber,
    DateTime? nextReviewDate,
  }) {
    return Flashcard(
      id: id ?? this.id,
      word: word ?? this.word,
      meaning: meaning ?? this.meaning,
      boxNumber: boxNumber ?? this.boxNumber,
      nextReviewDate: nextReviewDate ?? this.nextReviewDate,
    );
  }
}
