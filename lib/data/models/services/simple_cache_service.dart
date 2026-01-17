

import 'package:shared_preferences/shared_preferences.dart';


import 'package:rick_and_morty_app/data/models/character.dart';

class SimpleCacheService {
  static const String _cachedCharactersKey = 'cached_characters';
  static const String _lastCacheTimeKey = 'last_cache_time';
  
  // Сохранить персонажей в кеш
  Future<void> cacheCharacters(List<Character> characters) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Простой способ: сохраняем только ID и основные данные
      final List<String> characterStrings = characters.map((char) {
        return '${char.id}|${char.name}|${char.status}|${char.species}|${char.image}';
      }).toList();
      
      await prefs.setStringList(_cachedCharactersKey, characterStrings);
      await prefs.setString(_lastCacheTimeKey, DateTime.now().toIso8601String());
      
      print('💾 Кешировано ${characters.length} персонажей');
    } catch (e) {
      print('⚠️ Ошибка кеширования: $e');
    }
  }
  
  // Получить закешированных персонажей
  Future<List<Character>> getCachedCharacters() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final characterStrings = prefs.getStringList(_cachedCharactersKey);
      
      if (characterStrings == null || characterStrings.isEmpty) {
        return [];
      }
      
      print('📦 Загружаем кешированных персонажей: ${characterStrings.length}');
      
      // Парсим строки обратно в Character
      final List<Character> characters = [];
      for (final str in characterStrings) {
        final parts = str.split('|');
        if (parts.length >= 5) {
          characters.add(Character(
            id: int.parse(parts[0]),
            name: parts[1],
            status: parts[2],
            species: parts[3],
            type: '',
            gender: '',
            image: parts[4],
            locationName: 'Unknown',
            originName: 'Unknown',
          ));
        }
      }
      
      return characters;
      
    } catch (e) {
      print('⚠️ Ошибка загрузки кеша: $e');
      return [];
    }
  }
  
  // Проверить, есть ли кеш
  Future<bool> hasCachedData() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_cachedCharactersKey);
  }
  
  // Очистить кеш
  Future<void> clearCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cachedCharactersKey);
    await prefs.remove(_lastCacheTimeKey);
  }
  
  // Получить время последнего кеша
  Future<DateTime?> getLastCacheTime() async {
    final prefs = await SharedPreferences.getInstance();
    final timeString = prefs.getString(_lastCacheTimeKey);
    if (timeString != null) {
      return DateTime.tryParse(timeString);
    }
    return null;
  }
}