import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../data/datasources/local_datasource.dart';
import '../../data/repositories/flashcard_repository_impl.dart';
import '../../domain/repositories/flashcard_repository.dart';
import '../../domain/usecases/review_flashcard.dart';
import 'flashcards_notifier.dart';

class AppProviders extends StatelessWidget {
  final Widget child;
  final LocalDataSource? localDataSource;
  final FlashcardRepository? repository;

  const AppProviders({
    required this.child,
    this.localDataSource,
    this.repository,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<LocalDataSource>(
          create: (_) => localDataSource ?? LocalDataSource(),
        ),
        Provider<FlashcardRepository>(
          create: (context) =>
              repository ??
              FlashcardRepositoryImpl(context.read<LocalDataSource>()),
        ),
        Provider<ReviewFlashcardUseCase>(
          create: (context) =>
              ReviewFlashcardUseCase(context.read<FlashcardRepository>()),
        ),
        ChangeNotifierProvider<FlashcardsNotifier>(
          create: (context) => FlashcardsNotifier(
            repository: context.read<FlashcardRepository>(),
            reviewUseCase: context.read<ReviewFlashcardUseCase>(),
          ),
        ),
        ChangeNotifierProvider<ThemeModeNotifier>(
          create: (_) => ThemeModeNotifier(),
        ),
      ],
      child: child,
    );
  }
}

class ThemeModeNotifier extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  void updateTheme(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
  }
}
