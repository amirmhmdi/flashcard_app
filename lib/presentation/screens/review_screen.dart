import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/flashcard.dart';
import '../providers/flashcards_notifier.dart';
import 'dart:math';

class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  late List<Flashcard> _dueCards;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _dueCards = context.read<FlashcardsNotifier>().state.dueCards;
  }

  void _onSwipe(bool isCorrect) {
    if (_currentIndex >= _dueCards.length) return;
    final card = _dueCards[_currentIndex];
    context.read<FlashcardsNotifier>().reviewCard(card, isCorrect);
    setState(() {
      _currentIndex++;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_currentIndex >= _dueCards.length) {
      return Scaffold(
        appBar: AppBar(title: const Text('Review Session')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('🎉', style: TextStyle(fontSize: 64)),
              const SizedBox(height: 16),
              const Text(
                'All done!',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 32),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Back to Dashboard',
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final currentCard = _dueCards[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text('Review (${_dueCards.length - _currentIndex} left)'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24.0,
                  vertical: 16.0,
                ),
                child: Center(
                  child: Dismissible(
                    key: ValueKey(currentCard.id),
                    onDismissed: (direction) {
                      _onSwipe(direction == DismissDirection.startToEnd);
                    },
                    background: Container(
                      decoration: BoxDecoration(
                        color: Colors.green.shade400,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check, color: Colors.white, size: 48),
                          Text(
                            'Got it',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    secondaryBackground: Container(
                      decoration: BoxDecoration(
                        color: Colors.red.shade400,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.close, color: Colors.white, size: 48),
                          Text(
                            'Forgot',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      height: double.infinity,
                      child: _FlipCard(card: currentCard),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 12.0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  FloatingActionButton.extended(
                    heroTag: 'wrong',
                    backgroundColor:
                        Theme.of(context).brightness == Brightness.dark
                        ? Colors.red.withValues(alpha: 0.2)
                        : Colors.red.shade100,
                    foregroundColor: Colors.red,
                    elevation: 0,
                    onPressed: () => _onSwipe(false),
                    icon: const Icon(Icons.swipe_left),
                    label: const Text('Forgot'),
                  ),
                  FloatingActionButton.extended(
                    heroTag: 'correct',
                    backgroundColor:
                        Theme.of(context).brightness == Brightness.dark
                        ? Colors.green.withValues(alpha: 0.2)
                        : Colors.green.shade100,
                    foregroundColor: Colors.green,
                    elevation: 0,
                    onPressed: () => _onSwipe(true),
                    icon: const Icon(Icons.swipe_right),
                    label: const Text('Got it'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _FlipCard extends StatefulWidget {
  final Flashcard card;
  const _FlipCard({required this.card});

  @override
  State<_FlipCard> createState() => _FlipCardState();
}

class _FlipCardState extends State<_FlipCard> {
  bool _showMeaning = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => _showMeaning = !_showMeaning),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 500),
        switchInCurve: Curves.easeOutBack,
        switchOutCurve: Curves.easeInBack,
        transitionBuilder: (Widget child, Animation<double> animation) {
          final rotateAnim = Tween(begin: pi, end: 0.0).animate(animation);
          return AnimatedBuilder(
            animation: rotateAnim,
            child: child,
            builder: (context, child) {
              final isUnder = (ValueKey(_showMeaning) != child!.key);
              var tilt = ((animation.value - 0.5).abs() - 0.5) * 0.003;
              tilt *= isUnder ? -1.0 : 1.0;
              final value = isUnder
                  ? min(rotateAnim.value, pi / 2)
                  : rotateAnim.value;
              return Transform(
                transform: Matrix4.rotationY(value)..setEntry(3, 0, tilt),
                alignment: Alignment.center,
                child: child,
              );
            },
          );
        },
        child: Card(
          key: ValueKey(_showMeaning),
          color: _showMeaning
              ? (Theme.of(context).brightness == Brightness.dark
                    ? Colors.indigo.shade900.withValues(alpha: 0.5)
                    : Colors.indigo.shade50)
              : Theme.of(context).cardTheme.color,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _showMeaning ? 'Meaning' : 'Word',
                    style: TextStyle(
                      color: Theme.of(
                        context,
                      ).colorScheme.primary.withValues(alpha: 0.6),
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 48),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Text(
                        _showMeaning ? widget.card.meaning : widget.card.word,
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                              height: 1.4,
                            ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  // const Spacer(),
                  Icon(
                    Icons.touch_app,
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.2),
                    size: 32,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap to flip',
                    style: TextStyle(
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.3),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
