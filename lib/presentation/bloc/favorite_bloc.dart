import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:rick_and_morty_app/data/models/services/favorite_service.dart';
import '../../data/models/character.dart';

// События для избранного
abstract class FavoriteEvent extends Equatable {
  const FavoriteEvent();
  
  @override
  List<Object> get props => [];
}

class LoadFavoritesEvent extends FavoriteEvent {
  const LoadFavoritesEvent();
}

class AddFavoriteEvent extends FavoriteEvent {
  final Character character;
  
  const AddFavoriteEvent(this.character);
  
  @override
  List<Object> get props => [character];
}

class RemoveFavoriteEvent extends FavoriteEvent {
  final int characterId;
  
  const RemoveFavoriteEvent(this.characterId);
  
  @override
  List<Object> get props => [characterId];
}

class ToggleFavoriteEvent extends FavoriteEvent {
  final Character character;
  
  const ToggleFavoriteEvent(this.character);
  
  @override
  List<Object> get props => [character];
}

// Состояния для избранного
abstract class FavoriteState extends Equatable {
  const FavoriteState();
  
  @override
  List<Object> get props => [];
}

class FavoriteInitialState extends FavoriteState {
  const FavoriteInitialState();
}

class FavoriteLoadingState extends FavoriteState {
  const FavoriteLoadingState();
}

class FavoriteLoadedState extends FavoriteState {
  final List<Character> favorites;
  
  const FavoriteLoadedState(this.favorites);
  
  @override
  List<Object> get props => [favorites];
}

// BLoC для избранного
class FavoriteBloc extends Bloc<FavoriteEvent, FavoriteState> {
  final FavoriteService _favoriteService;
  
  FavoriteBloc(this._favoriteService) : super(const FavoriteInitialState()) {
    on<LoadFavoritesEvent>(_onLoadFavorites);
    on<AddFavoriteEvent>(_onAddFavorite);
    on<RemoveFavoriteEvent>(_onRemoveFavorite);
    on<ToggleFavoriteEvent>(_onToggleFavorite);
  }

  Future<void> _onLoadFavorites(
    LoadFavoritesEvent event,
    Emitter<FavoriteState> emit,
  ) async {
    emit(const FavoriteLoadingState());
    
    try {
      final favorites = _favoriteService.getFavorites();
      emit(FavoriteLoadedState(favorites));
    } catch (e) {
      emit(FavoriteLoadedState([]));
    }
  }

  Future<void> _onAddFavorite(
    AddFavoriteEvent event,
    Emitter<FavoriteState> emit,
  ) async {
    try {
      await _favoriteService.addFavorite(event.character);
      final favorites = _favoriteService.getFavorites();
      emit(FavoriteLoadedState(favorites));
    } catch (e) {
      // Обработка ошибок
      print('Error adding favorite: $e');
    }
  }

  Future<void> _onRemoveFavorite(
    RemoveFavoriteEvent event,
    Emitter<FavoriteState> emit,
  ) async {
    try {
      await _favoriteService.removeFavorite(event.characterId);
      final favorites = _favoriteService.getFavorites();
      emit(FavoriteLoadedState(favorites));
    } catch (e) {
      print('Error removing favorite: $e');
    }
  }

  Future<void> _onToggleFavorite(
    ToggleFavoriteEvent event,
    Emitter<FavoriteState> emit,
  ) async {
    try {
      if (_favoriteService.isFavorite(event.character.id)) {
        await _favoriteService.removeFavorite(event.character.id);
      } else {
        await _favoriteService.addFavorite(event.character);
      }
      
      final favorites = _favoriteService.getFavorites();
      emit(FavoriteLoadedState(favorites));
    } catch (e) {
      print('Error toggling favorite: $e');
    }
  }

  // Вспомогательный метод для проверки избранного
  bool isFavorite(int characterId) {
    return _favoriteService.isFavorite(characterId);
  }
}