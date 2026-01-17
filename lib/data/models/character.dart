import 'package:json_annotation/json_annotation.dart';
import 'package:hive/hive.dart';

part 'character.g.dart';

@JsonSerializable()
@HiveType(typeId: 0)
class Character  {//extends HiveObject убрал
  @HiveField(0)
  final int id;
  
  @HiveField(1)
  final String name;
  
  @HiveField(2)
  final String status;
  
  @HiveField(3)
  final String species;
  
  @HiveField(4)
  final String type;
  
  @HiveField(5)
  final String gender;
  
  @HiveField(6)
  final String image;
  
  @HiveField(7)
  final String locationName;
  
  @HiveField(8)
  final String originName;

  Character({
    required this.id,
    required this.name,
    required this.status,
    required this.species,
    required this.type,
    required this.gender,
    required this.image,
    required this.locationName,
    required this.originName,
  });

  factory Character.fromJson(Map<String, dynamic> json) {
     // Безопасное получение location
      final locationData = json['location'] as Map<String, dynamic>?;
      final locationName = locationData != null 
      ? (locationData['name'] as String? ?? 'Unknown')
      : 'Unknown';
      
      // Безопасное получение origin
      final originData = json['origin'] as Map<String, dynamic>?;
      final originName = originData != null
      ? (originData['name'] as String? ?? 'Unknown')
      : 'Unknown';
      

      return Character(
    id: json['id'] as int,
    name: json['name'] as String,
    status: json['status'] as String,
    species: json['species'] as String,
    type: json['type'] as String,
    gender: json['gender'] as String,
    image: json['image'] as String,
    locationName: locationName,
    originName: originName,
    // return Character(
    //   id: json['id'] as int,
    //   name: json['name'] as String,
    //   status: json['status'] as String,
    //   species: json['species'] as String,
    //   type: json['type'] as String,
    //   gender: json['gender'] as String,
    //   image: json['image'] as String,
    //   locationName: (json['location'] as Map<String, dynamic>)['name'] as String,
    //   originName: (json['origin'] as Map<String, dynamic>)['name'] as String,
    );
  }

  get location => null;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'status': status,
      'species': species,
      'type': type,
      'gender': gender,
      'image': image,
      'location': {'name': locationName},
      'origin': {'name': originName},
    };
  }
}