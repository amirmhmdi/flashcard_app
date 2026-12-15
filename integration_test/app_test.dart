import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flashcard_app/main.dart';
import 'package:flashcard_app/presentation/providers/providers.dart';
import 'package:flashcard_app/data/datasources/local_datasource.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'dart:io';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // Test environment directory for Hive
  final testPath = Directory.systemTemp.createTempSync('integration_test_hive').path;

  setUpAll(() async {
    Hive.init(testPath);
  });

  tearDownAll(() async {
    await Hive.deleteBoxFromDisk(LocalDataSource.boxName);
    await Hive.close();
  });

  testWidgets('Add a new flashcard and review it (End-to-End)', (tester) async {
    final container = ProviderContainer();
    final localDataSource = container.read(localDataSourceProvider);
    await localDataSource.init();

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const FlashcardApp(),
      ),
    );

    // Initial load stabilization
    await tester.pumpAndSettle();

    // Verify empty state initially on Dashboard
    expect(find.text('Total Cards'), findsOneWidget);
    expect(find.text('0'), findsWidgets);

    // Tap 'Add Card' floating button
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    // Find TextFields and enter data
    await tester.enterText(find.byType(TextFormField).first, 'Integration');
    await tester.enterText(find.byType(TextFormField).last, 'The act of combining components.');
    
    // Tap Save Card
    await tester.tap(find.text('Save Card'));
    // The dashboard's Start Review button has a repeating animation once a
    // due card exists, so pump a bounded interval instead of waiting to settle.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Verify card is added
    expect(find.text('1'), findsWidgets); // Total cards = 1, Due cards = 1 (because nextReview is default now)
    // Let the save confirmation snackbar clear before interacting with the
    // review controls at the bottom of the screen.
    await tester.pump(const Duration(seconds: 5));
    
    // Tap Start Review button
    await tester.tap(find.text('Start Review'));
    // The dashboard remains mounted beneath the review route, so its
    // repeating button animation would keep pumpAndSettle from completing.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Should see the Word
    expect(find.text('Integration'), findsOneWidget);

    // Tap the card to flip
    await tester.tap(find.text('Integration'));
    await tester.pumpAndSettle(const Duration(seconds: 1)); // Wait for flip animation

    // Should see the Meaning
    expect(find.text('The act of combining components.'), findsOneWidget);

    // Tap "Got it" to swipe right
    await tester.tap(find.byIcon(Icons.swipe_right));
    await tester.pumpAndSettle(const Duration(seconds: 1)); // Wait for swipe and state update

    // Should show the "All done!" celebration
    expect(find.text('All done!'), findsOneWidget);

    // Go back to Dashboard
    await tester.tap(find.text('Back to Dashboard'));
    await tester.pumpAndSettle();

    // Since it was answered correctly, it moved to box 2 (due in 3 days). So due cards should be 0.
    final zeroFinder = find.text('0');
    final oneFinder = find.text('1');
    expect(zeroFinder, findsWidgets); // Due cards = 0
    expect(oneFinder, findsWidgets); // Total cards = 1
  });
}
