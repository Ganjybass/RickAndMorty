


// import 'package:hive_flutter/hive_flutter.dart';
// import 'package:rick_and_morty_app/data/models/character_adapter.dart';

// class FavoriteService {
//   static const String _favoritesBox = 'favorites';
//   late Box<Character> _favoritesBoxInstance;

//   //иниц хайв
//   Future<void> init() async {
//     await Hive.initFlutter();
//     registerCharacterAdapter();
//     _favoritesBoxInstance = await Hive.openBox<Character>(_favoritesBox);
//   }
// }

import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:rick_and_morty_app/data/models/character.dart';
import 'package:rick_and_morty_app/data/models/character_adapter.dart';


class FavoriteService {
  static const String _favoritesBox = 'favorites';
  Box<Character>? _favoritesBoxInstance; // Изменили на nullable

  // Инициализация Hive
  Future<void> init() async {
    await Hive.initFlutter();
    
    // Если используем кодогенерацию, убедитесь что адаптер зарегистрирован
    // Если нет кодогенерации, регистрируем вручную:
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(CharacterAdapter());
    }
    
    _favoritesBoxInstance = await Hive.openBox<Character>(_favoritesBox);
    print('✅ DEBUG: Бокс избранного открыт, записей: ${_favoritesBoxInstance?.length ?? 0}');
  }

  // Проверяем инициализацию перед использованием
  Box<Character> _getBox() {
    if (_favoritesBoxInstance == null) {
      throw Exception('FavoriteService not initialized. Call init() first.');
    }
    return _favoritesBoxInstance!;
  }

  // Получить все избранные персонажи
  List<Character> getFavorites() {
    return _getBox().values.toList();
  }

  // Проверить, есть ли персонаж в избранном
  bool isFavorite(int characterId) {
    return _getBox().containsKey(characterId);
  }

  // Добавить в избранное
  Future<void> addFavorite(Character character) async {
    print('🟢 DEBUG: Добавляем персонажа ID=${character.id}, Name=${character.name}');
    
    await _getBox().put(character.id, character);
    print('🟢 DEBUG: Успешно сохранено! Всего избранных: ${_getBox().length}');
  }

  // Удалить из избранного
  Future<void> removeFavorite(int characterId) async {
    await _getBox().delete(characterId);
    print('🔴 DEBUG: Удален персонаж ID=$characterId');
  }

  // Очистить все избранное
  Future<void> clearFavorites() async {
    await _getBox().clear();
  }

  // Получить количество избранных
  int getFavoriteCount() {
    return _getBox().length;
  }

  // Закрыть бокс
  Future<void> close() async {
    await _favoritesBoxInstance?.close();
  }
}