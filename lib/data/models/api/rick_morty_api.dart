import 'package:dio/dio.dart';
import 'package:rick_and_morty_app/data/models/character.dart';

class RickMortyApi {
  final Dio _dio;

  RickMortyApi() : _dio = Dio(BaseOptions(
    baseUrl: 'https://rickandmortyapi.com/api/',
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ));


  Future<Map<String, dynamic>> getCharacters({int page = 1}) async {
    try {
      final response = await _dio.get(
        'character',
        queryParameters: {'page': page},
      );
      
      if (response.statusCode == 200) {
        return response.data as Map<String, dynamic>;
      } else {
        throw Exception('Failed to load characters: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load characters: $e');
    }
  }

  // Метод для получения конкретного персонажа по ID
  Future<Character> getCharacterById(int id) async {
    try {
      final response = await _dio.get('character/$id');
      
      if (response.statusCode == 200) {
        return Character.fromJson(response.data as Map<String, dynamic>);
      } else {
        throw Exception('Failed to load character: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load character: $e');
    }
  }
}