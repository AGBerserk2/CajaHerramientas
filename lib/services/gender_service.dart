import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_keys.dart';

class GenderResult {
  final String name;
  final String? gender;
  final double? probability;

  GenderResult({required this.name, required this.gender, required this.probability});

  factory GenderResult.fromJson(Map<String, dynamic> json) {
    return GenderResult(
      name: json['name'] as String,
      gender: json['gender'] as String?,
      probability: (json['probability'] as num?)?.toDouble(),
    );
  }
}

class GenderService {
  Future<GenderResult> predictGender(String name) async {
    final params = {'name': name};
    if (genderizeApiKey.isNotEmpty) params['apikey'] = genderizeApiKey;
    final uri = Uri.https('api.genderize.io', '/', params);
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Error al consultar la API (${response.statusCode})');
    }

    return GenderResult.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }
}
