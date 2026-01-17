import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:rick_and_morty_app/data/models/repository/character_repository.dart';
import 'package:rick_and_morty_app/data/models/services/favorite_service.dart';
import 'package:rick_and_morty_app/presentation/bloc/favorite_bloc.dart';
import 'package:rick_and_morty_app/presentation/screens/favorite_screen.dart';
import 'presentation/bloc/character_bloc.dart';
import 'presentation/screens/character_list_screen.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  print('🚀 Запуск приложения...');
  
  // 1. Инициализируем Hive СРАЗУ
  await Hive.initFlutter();
  print('✅ Hive инициализирован');
  
  // 2. Создаем и инициализируем сервис избранного ДО runApp
  final favoriteService = FavoriteService();
  await favoriteService.init();
  print('✅ FavoriteService инициализирован');
  
  runApp(MyApp(favoriteService: favoriteService));
}

class MyApp extends StatelessWidget {
  final FavoriteService favoriteService;
  
  const MyApp({super.key, required this.favoriteService});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => CharacterBloc(CharacterRepository()),
        ),
        BlocProvider(
          create: (context) => FavoriteBloc(favoriteService),
        ),
      ],
      child: MaterialApp(
        title: 'Rick and Morty',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true,
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF24282F),
            foregroundColor: Colors.white,
            elevation: 4,
          ),
        ),
        home: const MainScreen(),
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  
  final List<Widget> _screens = [
    const CharacterListScreen(),
    const FavoriteScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
          
          if (index == 1) {
            // Обновляем список избранного при переходе
            context.read<FavoriteBloc>().add(const LoadFavoritesEvent());
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Characters',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: 'Favorites',
          ),
        ],
      ),
    );
  }
}