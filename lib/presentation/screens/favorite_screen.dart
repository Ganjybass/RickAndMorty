import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rick_and_morty_app/presentation/wigets/character_card.dart';
import '../bloc/favorite_bloc.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  // Типы сортировки
  final List<String> _sortOptions = ['Name A-Z', 'Name Z-A', 'Status', 'Species'];
  String _selectedSort = 'Name A-Z';
  
  @override
  void initState() {
    super.initState();
    context.read<FavoriteBloc>().add(const LoadFavoritesEvent());
  }
  
  // Метод сортировки
  List<dynamic> _sortFavorites(List<dynamic> favorites) {
    switch (_selectedSort) {
      case 'Name Z-A':
        return List.from(favorites)..sort((a, b) => b.name.compareTo(a.name));
      case 'Status':
        return List.from(favorites)..sort((a, b) => a.status.compareTo(b.status));
      case 'Species':
        return List.from(favorites)..sort((a, b) => a.species.compareTo(b.species));
      case 'Name A-Z':
      default:
        return List.from(favorites)..sort((a, b) => a.name.compareTo(b.name));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorites'),
        centerTitle: true,
        actions: [
          // Выпадающий список для сортировки
          BlocBuilder<FavoriteBloc, FavoriteState>(
            builder: (context, state) {
              if (state is FavoriteLoadedState && state.favorites.isNotEmpty) {
                return PopupMenuButton<String>(
                  onSelected: (value) {
                    setState(() {
                      _selectedSort = value;
                    });
                  },
                  itemBuilder: (context) {
                    return _sortOptions.map((option) {
                      return PopupMenuItem<String>(
                        value: option,
                        child: Row(
                          children: [
                            Icon(
                              _selectedSort == option 
                                ? Icons.check 
                                : null,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(option),
                          ],
                        ),
                      );
                    }).toList();
                  },
                  icon: const Icon(Icons.sort),
                  tooltip: 'Sort favorites',
                );
              }
              return const SizedBox.shrink();
            },
          ),
          
          // Кнопка очистки
          BlocBuilder<FavoriteBloc, FavoriteState>(
            builder: (context, state) {
              if (state is FavoriteLoadedState && state.favorites.isNotEmpty) {
                return IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _showClearConfirmationDialog(context),
                  tooltip: 'Clear all favorites',
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: BlocBuilder<FavoriteBloc, FavoriteState>(
        builder: (context, state) {
          if (state is FavoriteInitialState || state is FavoriteLoadingState) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }
          
          if (state is FavoriteLoadedState) {
            List<dynamic> favorites = state.favorites;
            
            if (favorites.isEmpty) {
              return _buildEmptyState();
            }
            
            // Применяем сортировку
            favorites = _sortFavorites(favorites);
            
            return ListView.builder(
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                final character = favorites[index];
                
                return Dismissible(
                  key: Key('favorite_${character.id}'),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: const Icon(
                      Icons.delete,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                  confirmDismiss: (direction) async {
                    // Показываем диалог подтверждения
                    return await _showDeleteConfirmationDialog(context, character.name);
                  },
                  onDismissed: (direction) {
                    _removeFavorite(context, character.id, character.name);
                  },
                  child: CharacterCard(
                    character: character,
                    isFavorite: true,
                    onFavoritePressed: () {
                      _removeFavorite(context, character.id, character.name);
                    },
                  ),
                );
              },
            );
          }
          
          return const Center(
            child: Text('Something went wrong'),
          );
        },
      ),
    );
  }
  
  // Пустое состояние
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.favorite_border,
            size: 80,
            color: Colors.grey,
          ),
          const SizedBox(height: 20),
          const Text(
            'No favorites yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Tap the star icon on characters\nto add them here',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
  onPressed: () {
    // Просто ничего не делаем или можно закрыть экран
    // Навигацию реализуем позже
  },
  icon: const Icon(Icons.person),
  label: const Text('Browse Characters'),
),
          // ElevatedButton.icon(
          //   onPressed: () {
          //     // Переход обратно к списку персонажей
          //     if (context.findAncestorStateOfType<_MainScreenState>() != null) {
          //       context.findAncestorStateOfType<_MainScreenState>()?.setState(() {
          //         // Меняем индекс навбара на 0 (Characters)
          //       });
          //     }
          //   },
          //   icon: const Icon(Icons.person),
          //   label: const Text('Browse Characters'),
          // ),
        ],
      ),
    );
  }
  
  // Удалить из избранного
  void _removeFavorite(BuildContext context, int characterId, String characterName) {
    context.read<FavoriteBloc>().add(RemoveFavoriteEvent(characterId));
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Removed $characterName from favorites'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            // Нужно будет восстановить персонажа
            // Для этого нужно хранить удаленного персонажа
          },
        ),
      ),
    );
  }
  
  // Диалог подтверждения удаления
  Future<bool> _showDeleteConfirmationDialog(BuildContext context, String name) async {
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove from favorites?'),
        content: Text('Remove $name from favorites?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Remove',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    ) ?? false;
  }
  
  // Диалог очистки всех избранных
  void _showClearConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear all favorites?'),
        content: const Text('This will remove all characters from favorites.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              // TODO: Реализовать очистку всех избранных
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('All favorites cleared'),
                ),
              );
            },
            child: const Text(
              'Clear All',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}