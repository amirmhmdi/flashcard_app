import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'data/datasources/local_datasource.dart';
import 'presentation/providers/providers.dart';
import 'presentation/theme/app_theme.dart';
import 'presentation/screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive before running the app
  final localDataSource = LocalDataSource();
  await localDataSource.init();

  runApp(
    AppProviders(localDataSource: localDataSource, child: const FlashcardApp()),
  );
}

class FlashcardApp extends StatelessWidget {
  const FlashcardApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<ThemeModeNotifier>().themeMode;

    return MaterialApp(
      title: 'Flashcards HQ',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
