

import 'package:hive/hive.dart';
import 'package:rick_and_morty_app/data/models/character.dart';

class CacheService {
  static const String _charactersBoxName = 'cached_characters'; // Изменил имя
  Box<Character>? _charactersBox; // Оставил как есть
  
  Future<void> init() async {
    if (!Hive.isAdapterRegistered(1)) { // Используем typeId = 1
      Hive.registerAdapter<Character>(_CharacterAdapter());
    }
    _charactersBox = await Hive.openBox<Character>(_charactersBoxName);
  }
  
  // Сохранить персонажей в кеш
  Future<void> cacheCharacters(List<Character> characters, int page) async {
    if (_charactersBox == null) {
      await init();
    }
    
    for (final character in characters) {
      await _charactersBox?.put(character.id, character);
    }

    // Создаем специального персонажа с ID=0 для метаданных
  final metadataCharacter = Character(
    id: 0, // ID=0 для метаданных
    name: '__metadata__',
    status: page.toString(), // Используем поле status для хранения номера страницы
    species: '',
    type: '',
    gender: '',
    image: '',
    locationName: '',
    originName: '',
  );
  
    // Сохраняем метаданные о последней загруженной странице
    await _charactersBox?.put(0, metadataCharacter);
  }
  
  // Получить закешированных персонажей
  List<Character> getCachedCharacters() {
    if (_charactersBox == null) return [];
    
    final characters = _charactersBox!.values.toList();
    // Убираем метаданные из списка персонажей
    return characters.where((char) => char.id > 0).toList();
  }

  // Фильтруем только реальных персонажей (ID > 0)
  int getLastCachedPage() {
  final metadata = _charactersBox?.get(0);
  if (metadata != null && metadata.id == 0) {
    return int.tryParse(metadata.status) ?? 0;
  }
  return 0;
}
  
  // Очистить кеш
  Future<void> clearCache() async {
    await _charactersBox?.clear();
  }
  
  // Проверить, есть ли кешированные данные
  bool hasCachedData() {
    return (_charactersBox?.length ?? 0) > 0;
  }
}

// Простой адаптер
class _CharacterAdapter extends TypeAdapter<Character> {
  @override
  final int typeId = 1; // Другой typeId чтобы не конфликтовать с FavoriteService

  @override
  Character read(BinaryReader reader) {
    return Character(
      id: reader.readInt(),
      name: reader.readString(),
      status: reader.readString(),
      species: reader.readString(),
      type: reader.readString(),
      gender: reader.readString(),
      image: reader.readString(),
      locationName: reader.readString(),
      originName: reader.readString(),
    );
  }

  @override
  void write(BinaryWriter writer, Character obj) {
    writer.writeInt(obj.id);
    writer.writeString(obj.name);
    writer.writeString(obj.status);
    writer.writeString(obj.species);
    writer.writeString(obj.type);
    writer.writeString(obj.gender);
    writer.writeString(obj.image);
    writer.writeString(obj.locationName);
    writer.writeString(obj.originName);
  }
}