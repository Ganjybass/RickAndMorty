import 'package:hive/hive.dart';
import 'character.dart';

// Регистрируем адаптер
void registerCharacterAdapter() {
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(CharacterAdapter());
  }
}