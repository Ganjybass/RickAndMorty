import 'package:rick_and_morty_app/data/models/character.dart';
import 'package:rick_and_morty_app/data/models/services/simple_cache_service.dart';

import '../api/rick_morty_api.dart';


class CharacterRepository {
  final RickMortyApi _api = RickMortyApi();
  final SimpleCacheService _cacheService = SimpleCacheService();
  final List<Character> _characters = [];
  int _currentPage = 1;
  bool _hasMore = true;
  bool _isOfflineMode = false;

  Future<List<Character>> getInitialCharacters() async {
    _currentPage = 1;
    _characters.clear();
    
    try {
      // Пытаемся загрузить из сети
      final data = await _api.getCharacters(page: _currentPage);
      _hasMore = data['info']['next'] != null;
      _isOfflineMode = false;
      
      final results = data['results'] as List<dynamic>;
      final characters = results.map((json) => Character.fromJson(json)).toList();
      
      // Кешируем данные
      await _cacheService.cacheCharacters(characters);
      
      _characters.addAll(characters);
      return _characters;
      
    } catch (e) {
      print('🌐 Нет интернета, пробуем кеш...');
      _isOfflineMode = true;
      
      // Загружаем из кеша
      final cached = await _cacheService.getCachedCharacters();
      if (cached.isNotEmpty) {
        _characters.addAll(cached);
        print('📦 Используем кешированные данные: ${cached.length} персонажей');
        return _characters;
      }
      
      throw Exception('Нет подключения к интернету и кеш пуст');
    }
  }

  Future<List<Character>> loadMoreCharacters() async {
    if (!_hasMore || _isOfflineMode) return _characters;
    
    _currentPage++;
    
    try {
      final data = await _api.getCharacters(page: _currentPage);
      _hasMore = data['info']['next'] != null;
      
      final results = data['results'] as List<dynamic>;
      final newCharacters = results.map((json) => Character.fromJson(json)).toList();
      
      _characters.addAll(newCharacters);
      return _characters;
    } catch (e) {
      print('⚠️ Ошибка загрузки страницы $_currentPage: $e');
      return _characters;
    }
  }

  bool get hasMore => _hasMore;
  List<Character> get characters => _characters;
  bool get isOfflineMode => _isOfflineMode;
}
