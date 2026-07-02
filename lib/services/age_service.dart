import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_keys.dart';

class AgeResult {
  final String name;
  final int? age;

  AgeResult({required this.name, required this.age});

  factory AgeResult.fromJson(Map<String, dynamic> json) {
    return AgeResult(
      name: json['name'] as String,
      age: json['age'] as int?,
    );
  }
}

enum AgeCategory { joven, adulto, anciano, desconocido }

AgeCategory categorizeAge(int? age) {
  if (age == null) return AgeCategory.desconocido;
  if (age < 18) return AgeCategory.joven;
  if (age < 60) return AgeCategory.adulto;
  return AgeCategory.anciano;
}

class AgeService {
  Future<AgeResult> predictAge(String name) async {
    final params = {'name': name};
    if (agifyApiKey.isNotEmpty) params['apikey'] = agifyApiKey;
    final uri = Uri.https('api.agify.io', '/', params);
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Error al consultar la API (${response.statusCode})');
    }

    return AgeResult.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }
}
