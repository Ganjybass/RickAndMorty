import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:rick_and_morty_app/data/models/repository/character_repository.dart';
import '../../data/models/character.dart';

// События
abstract class CharacterEvent extends Equatable {
  const CharacterEvent();
  
  @override
  List<Object> get props => [];
}

class LoadCharactersEvent extends CharacterEvent {
  const LoadCharactersEvent();
}

class LoadMoreCharactersEvent extends CharacterEvent {
  const LoadMoreCharactersEvent();
}

// Состояния
abstract class CharacterState extends Equatable {
  const CharacterState();
  
  @override
  List<Object> get props => [];
}

class CharacterInitialState extends CharacterState {
  const CharacterInitialState();
}

class CharacterLoadingState extends CharacterState {
  const CharacterLoadingState();
}

class CharacterLoadedState extends CharacterState {
  final List<Character> characters;
  final bool hasMore;
  final bool isOfflineMode;
  
  const CharacterLoadedState({
    required this.characters,
    required this.hasMore,
    this.isOfflineMode = false, // По умолчанию false

  });
  
  @override
  List<Object> get props => [characters, hasMore];
}

class CharacterErrorState extends CharacterState {
  final String message;
  
  const CharacterErrorState(this.message);
  
  @override
  List<Object> get props => [message];
}

// BLoC
class CharacterBloc extends Bloc<CharacterEvent, CharacterState> {
  final CharacterRepository _repository;

  bool isCharacterFavorite(int characterId) {
  // Нужно будет передать FavoriteBloc через конструктор
  // Пока вернем заглушку
  return false;
}
  
  CharacterBloc(this._repository) : super(const CharacterInitialState()) {
    on<LoadCharactersEvent>(_onLoadCharacters);
    on<LoadMoreCharactersEvent>(_onLoadMoreCharacters);
  }

  Future<void> _onLoadCharacters(
    LoadCharactersEvent event,
    Emitter<CharacterState> emit,
  ) async {
    emit(const CharacterLoadingState());
    
    try {
      final characters = await _repository.getInitialCharacters();
      emit(CharacterLoadedState(
        characters: characters,
        hasMore: _repository.hasMore,
        isOfflineMode: _repository.isOfflineMode, // Передаем состояние

      ));
    } catch (e) {
    // Проверяем, есть ли кешированные данные
    final cachedCharacters = _repository.characters;
    if (cachedCharacters.isNotEmpty) {
      emit(CharacterLoadedState(
        characters: cachedCharacters,
        hasMore: false,
        isOfflineMode: true,
      ));
    } else {
      emit(CharacterErrorState(e.toString()));
     }
   }
 }

  Future<void> _onLoadMoreCharacters(
    LoadMoreCharactersEvent event,
    Emitter<CharacterState> emit,
  ) async {
    final currentState = state;
    if (currentState is! CharacterLoadedState || !currentState.hasMore) {
      return;
    }
    
    try {
      final characters = await _repository.loadMoreCharacters();
      emit(CharacterLoadedState(
        characters: characters,
        hasMore: _repository.hasMore,
      ));
    } catch (e) {
      // Можно добавить обработку ошибок при пагинации
      print('Error loading more: $e');
    }
  }
}