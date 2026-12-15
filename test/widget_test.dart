import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flashcard_app/domain/entities/flashcard.dart';
import 'package:flashcard_app/domain/repositories/flashcard_repository.dart';
import 'package:flashcard_app/presentation/providers/providers.dart';
import 'package:flashcard_app/presentation/screens/home_screen.dart';
import 'package:flashcard_app/presentation/screens/add_card_screen.dart';
import 'package:flashcard_app/presentation/screens/review_screen.dart';

class FakeFlashcardRepository implements FlashcardRepository {
  final List<Flashcard> _cards;

  FakeFlashcardRepository(List<Flashcard> cards) : _cards = List.from(cards);

  @override
  Future<List<Flashcard>> getFlashcards() async => _cards;

  @override
  Future<void> addFlashcard(Flashcard card) async {
    _cards.add(card);
  }

  @override
  Future<void> updateFlashcard(Flashcard card) async {
    final index = _cards.indexWhere((c) => c.id == card.id);
    if (index != -1) {
      _cards[index] = card;
    }
  }

  @override
  Future<void> deleteFlashcard(String id) async {
    _cards.removeWhere((c) => c.id == id);
  }
}

void main() {
  Widget createWidgetUnderTest(FlashcardRepository repository, Widget child) {
    return AppProviders(
      repository: repository,
      child: MaterialApp(home: child),
    );
  }

  group('HomeScreen Tests', () {
    testWidgets('Shows correct counts and empty state message', (
      WidgetTester tester,
    ) async {
      final repository = FakeFlashcardRepository([]);
      await tester.pumpWidget(
        createWidgetUnderTest(repository, const HomeScreen()),
      );
      // We can't use pumpAndSettle right away due to repeating animations if due cars show Start Review,
      // but here there are 0 cards, so Start Review button is NOT shown. Wait for fade-in animations.
      await tester.pumpAndSettle();

      expect(find.text('Total Cards'), findsOneWidget);
      expect(find.text('Due for Review'), findsOneWidget);
      expect(find.text('0'), findsNWidgets(2));
      expect(find.text('Start Review'), findsNothing);
    });

    testWidgets('Shows Start Review button if cards are due', (
      WidgetTester tester,
    ) async {
      final repository = FakeFlashcardRepository([
        Flashcard(
          id: '1',
          word: 'Apple',
          meaning: 'Mac',
          nextReviewDate: DateTime.now().subtract(const Duration(days: 1)),
        ),
      ]);
      await tester.pumpWidget(
        createWidgetUnderTest(repository, const HomeScreen()),
      );

      // Infinite animation means we must specify exact pumping instead of pumpAndSettle.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Start Review'), findsOneWidget);
    });
  });

  group('AddCardScreen Tests', () {
    testWidgets('Validation errors when fields are empty', (
      WidgetTester tester,
    ) async {
      final repository = FakeFlashcardRepository([]);
      await tester.pumpWidget(
        createWidgetUnderTest(repository, const AddCardScreen()),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save Card'));
      await tester.pumpAndSettle();

      expect(find.text('Please enter a word'), findsOneWidget);
      expect(find.text('Please enter the meaning'), findsOneWidget);
    });

    testWidgets('Saves card on valid submission', (WidgetTester tester) async {
      final repository = FakeFlashcardRepository([]);
      await tester.pumpWidget(
        createWidgetUnderTest(repository, const AddCardScreen()),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).first, 'Flutter');
      await tester.enterText(find.byType(TextFormField).last, 'UI Toolkit');
      await tester.tap(find.text('Save Card'));
      await tester.pumpAndSettle();

      final cards = await repository.getFlashcards();
      expect(cards.length, 1);
      expect(cards.first.word, 'Flutter');
      expect(cards.first.meaning, 'UI Toolkit');
    });
  });

  group('ReviewScreen Tests', () {
    testWidgets('Shows done state when no cards', (WidgetTester tester) async {
      final repository = FakeFlashcardRepository([]);
      await tester.pumpWidget(
        createWidgetUnderTest(repository, const ReviewScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text('All done!'), findsOneWidget);
    });

    testWidgets('Shows flashcard and flips to meaning', (
      WidgetTester tester,
    ) async {
      final repository = FakeFlashcardRepository([
        Flashcard(
          id: '1',
          word: 'Test Word',
          meaning: 'Test Meaning',
          nextReviewDate: DateTime.now().subtract(const Duration(days: 1)),
        ),
      ]);
      await tester.pumpWidget(
        createWidgetUnderTest(repository, const HomeScreen()),
      );

      // Wait for provider to load cards and animations to play
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));

      // Navigate to ReviewScreen
      await tester.tap(find.text('Start Review'));
      await tester.pumpAndSettle();

      expect(find.text('Test Word'), findsOneWidget);
      expect(find.text('Test Meaning'), findsNothing);

      await tester.tap(find.text('Test Word'));
      await tester.pumpAndSettle();

      expect(find.text('Test Meaning'), findsOneWidget);
      expect(find.text('Test Word'), findsNothing);
    });

    testWidgets('Long word and meaning can be scrolled without overflow', (
      WidgetTester tester,
    ) async {
      final longWord = List.filled(200, 'LongWord').join(' ');
      final longMeaning = List.filled(200, 'LongMeaning').join(' ');
      final repository = FakeFlashcardRepository([
        Flashcard(
          id: '1',
          word: longWord,
          meaning: longMeaning,
          nextReviewDate: DateTime.now().subtract(const Duration(days: 1)),
        ),
      ]);
      await tester.pumpWidget(
        createWidgetUnderTest(repository, const HomeScreen()),
      );

      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.text('Start Review'));
      await tester.pumpAndSettle();

      final cardTextScrollView = find.byType(SingleChildScrollView);
      var scrollable = tester.state<ScrollableState>(
        find.descendant(
          of: cardTextScrollView,
          matching: find.byType(Scrollable),
        ),
      );
      expect(scrollable.position.maxScrollExtent, greaterThan(0));
      expect(tester.takeException(), isNull);

      await tester.drag(cardTextScrollView, const Offset(0, -300));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Word'));
      await tester.pumpAndSettle();

      scrollable = tester.state<ScrollableState>(
        find.descendant(
          of: cardTextScrollView,
          matching: find.byType(Scrollable),
        ),
      );
      expect(scrollable.position.maxScrollExtent, greaterThan(0));
      expect(tester.takeException(), isNull);
    });

    testWidgets('Swiping updates card and moves to next', (
      WidgetTester tester,
    ) async {
      final repository = FakeFlashcardRepository([
        Flashcard(
          id: 'A',
          word: 'A Word',
          meaning: 'A Meaning',
          nextReviewDate: DateTime.now().subtract(const Duration(days: 1)),
        ),
        Flashcard(
          id: 'B',
          word: 'B Word',
          meaning: 'B Meaning',
          nextReviewDate: DateTime.now().subtract(const Duration(days: 1)),
        ),
      ]);
      await tester.pumpWidget(
        createWidgetUnderTest(repository, const HomeScreen()),
      );

      // Wait for provider to load cards and animations to play
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));

      // Navigate to ReviewScreen
      await tester.tap(find.text('Start Review'));
      await tester.pumpAndSettle();

      expect(find.text('A Word'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.swipe_right));
      await tester.pump(); // Start swipe logic
      await tester.pump(
        const Duration(milliseconds: 500),
      ); // allow cards load/transitions

      final cards = await repository.getFlashcards();
      expect(cards.firstWhere((c) => c.id == 'A').boxNumber, 2);

      expect(find.text('B Word'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.swipe_left));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      final updatedCards = await repository.getFlashcards();
      expect(updatedCards.firstWhere((c) => c.id == 'B').boxNumber, 1);

      expect(find.text('All done!'), findsOneWidget);
    });
  });
}
