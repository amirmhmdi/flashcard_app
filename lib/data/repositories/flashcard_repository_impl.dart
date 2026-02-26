import '../../domain/entities/flashcard.dart';
import '../../domain/repositories/flashcard_repository.dart';
import '../datasources/local_datasource.dart';
import '../models/flashcard_model.dart';

class FlashcardRepositoryImpl implements FlashcardRepository {
  final LocalDataSource localDataSource;

  FlashcardRepositoryImpl(this.localDataSource);

  @override
  Future<List<Flashcard>> getFlashcards() async {
    final models = await localDataSource.getFlashcards();
    return models.map((e) => e.toEntity()).toList();
  }

  @override
  Future<void> addFlashcard(Flashcard card) async {
    final model = FlashcardModel.fromEntity(card);
    await localDataSource.addFlashcard(model);
  }

  @override
  Future<void> updateFlashcard(Flashcard card) async {
    final model = FlashcardModel.fromEntity(card);
    await localDataSource.updateFlashcard(model);
  }

  @override
  Future<void> deleteFlashcard(String id) async {
    await localDataSource.deleteFlashcard(id);
  }
}
