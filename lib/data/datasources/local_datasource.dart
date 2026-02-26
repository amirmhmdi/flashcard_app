import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/flashcard_model.dart';

class LocalDataSource {
  static const String boxName = 'flashcardsBox';
  
  Box<FlashcardModel>? _box;

  Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(FlashcardModelAdapter());
    _box = await Hive.openBox<FlashcardModel>(boxName);
  }

  Future<List<FlashcardModel>> getFlashcards() async {
    if (_box == null) await init();
    return _box?.values.toList() ?? [];
  }

  Future<void> addFlashcard(FlashcardModel card) async {
    if (_box == null) await init();
    await _box?.put(card.id, card);
  }

  Future<void> updateFlashcard(FlashcardModel card) async {
    if (_box == null) await init();
    await _box?.put(card.id, card);
  }

  Future<void> deleteFlashcard(String id) async {
    if (_box == null) await init();
    await _box?.delete(id);
  }
}
