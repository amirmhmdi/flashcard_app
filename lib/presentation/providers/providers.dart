import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/local_datasource.dart';
import '../../data/repositories/flashcard_repository_impl.dart';
import '../../domain/repositories/flashcard_repository.dart';
import '../../domain/usecases/review_flashcard.dart';
import 'flashcards_notifier.dart';
import 'flashcards_state.dart';

final localDataSourceProvider = Provider<LocalDataSource>((ref) {
  return LocalDataSource();
});

final flashcardRepositoryProvider = Provider<FlashcardRepository>((ref) {
  final dataSource = ref.watch(localDataSourceProvider);
  return FlashcardRepositoryImpl(dataSource);
});

final reviewFlashcardUseCaseProvider = Provider<ReviewFlashcardUseCase>((ref) {
  final repository = ref.watch(flashcardRepositoryProvider);
  return ReviewFlashcardUseCase(repository);
});

final flashcardsNotifierProvider = NotifierProvider<FlashcardsNotifier, FlashcardsState>(FlashcardsNotifier.new);
