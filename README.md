# Flashcard App

A comprehensive and polished Flashcard application built using Flutter. This app utilizes a Spaced Repetition System (the Leitner System) to help users retain information effectively.

## ✨ Features

- **Spaced Repetition System (Leitner)**: Employs a 5-box spaced repetition algorithm where correctly answered cards are reviewed less frequently, while incorrectly answered cards are brought back to the foreground to reinforce learning.
- **Card Management**: Add custom flashcards composed of a "Word" and a "Meaning".
- **Swipe-to-Review**: Intuitive review mechanism. Swipe right for "Got it" (moves card to higher box) and swipe left for "Forgot" (moves card back to box 1).
- **Interactive Flashcards**: Smooth, 3D animated card flips to reveal the card's meaning.
- **Dark & Light Mode Support**: Beautifully themed user interface tailored for both environments with a quick toggle on the home screen.
- **Local Persistence**: User cards and review times are saved reliably using `Hive`, a fast key-value local database.

## 🏗️ Architecture & Technology Stack

This application heavily utilizes modern Flutter paradigms and promotes a clean structure:

- **Clean Architecture Pattern**: Divided cleanly into `Domain`, `Data`, and `Presentation` layers.
- **State Management**: Reactive and predictable state management using `flutter_riverpod` (specifically the new `NotifierProvider` APIs).
- **Local Database**: Fast NoSQL persistence using `hive` and `hive_flutter`.
- **UI Animation**: Polished and expressive animations crafted heavily with `flutter_animate`.
- **Unit and Widget Testing**: Test suites ensuring the application structure and interactions behave appropriately utilizing mocked dependencies.

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (>=3.38.4)
- Dart SDK (>=3.10.7)

### Installation

1. Clone this repository to your local machine.
2. Run standard pub get:
   ```bash
   flutter pub get
   ```
3. Run the application:
   ```bash
   flutter run
   ```

## 🧪 Running Tests

The application comprises integration and widget tests to guarantee robustness and reliability. Make sure dependencies are cached, then run:

```bash
flutter test
```

## 📂 Project Structure

```text
lib/
├── data/
│   ├── datasources/local_datasource.dart     # Hive setup and database management
│   └── repositories/flashcard_repository_impl.dart
├── domain/
│   ├── entities/flashcard.dart               # Core flashcard entity
│   ├── repositories/flashcard_repository.dart
│   └── usecases/review_flashcard.dart        # Logic processing the Leitner review mechanics
├── presentation/
│   ├── providers/                            # Riverpod providers & Notifiers
│   ├── screens/                              # UI: Home, Review, and Add Card views
│   └── theme/app_theme.dart                  # Theming configuration
└── main.dart                                 # Entry point & App module definition
```
