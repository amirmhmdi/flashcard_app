import 'package:hive/hive.dart';
import '../../domain/entities/flashcard.dart';

class FlashcardModel {
  final String id;
  final String word;
  final String meaning;
  final int boxNumber;
  final DateTime nextReviewDate;

  FlashcardModel({
    required this.id,
    required this.word,
    required this.meaning,
    required this.boxNumber,
    required this.nextReviewDate,
  });

  factory FlashcardModel.fromEntity(Flashcard entity) {
    return FlashcardModel(
      id: entity.id,
      word: entity.word,
      meaning: entity.meaning,
      boxNumber: entity.boxNumber,
      nextReviewDate: entity.nextReviewDate,
    );
  }

  Flashcard toEntity() {
    return Flashcard(
      id: id,
      word: word,
      meaning: meaning,
      boxNumber: boxNumber,
      nextReviewDate: nextReviewDate,
    );
  }
}

class FlashcardModelAdapter extends TypeAdapter<FlashcardModel> {
  @override
  final int typeId = 0;

  @override
  FlashcardModel read(BinaryReader reader) {
    return FlashcardModel(
      id: reader.read() as String,
      word: reader.read() as String,
      meaning: reader.read() as String,
      boxNumber: reader.read() as int,
      nextReviewDate: DateTime.fromMillisecondsSinceEpoch(reader.read() as int),
    );
  }

  @override
  void write(BinaryWriter writer, FlashcardModel obj) {
    writer.write(obj.id);
    writer.write(obj.word);
    writer.write(obj.meaning);
    writer.write(obj.boxNumber);
    writer.write(obj.nextReviewDate.millisecondsSinceEpoch);
  }
}
