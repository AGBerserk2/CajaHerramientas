import 'dart:convert';
import 'package:http/http.dart' as http;

class Pokemon {
  final String name;
  final int baseExperience;
  final String? spriteUrl;
  final String? cryUrl;
  final List<String> abilities;

  Pokemon({
    required this.name,
    required this.baseExperience,
    required this.spriteUrl,
    required this.cryUrl,
    required this.abilities,
  });

  factory Pokemon.fromJson(Map<String, dynamic> json) {
    final sprites = json['sprites'] as Map<String, dynamic>?;
    final cries = json['cries'] as Map<String, dynamic>?;
    final abilitiesJson = json['abilities'] as List<dynamic>? ?? [];

    return Pokemon(
      name: json['name'] as String,
      baseExperience: json['base_experience'] as int? ?? 0,
      spriteUrl: sprites?['front_default'] as String?,
      cryUrl: cries?['latest'] as String?,
      abilities: abilitiesJson
          .map((a) => ((a as Map<String, dynamic>)['ability']
              as Map<String, dynamic>)['name'] as String)
          .toList(),
    );
  }
}

class PokemonService {
  Future<Pokemon> getPokemon(String name) async {
    final uri = Uri.https('pokeapi.co', '/api/v2/pokemon/${name.toLowerCase().trim()}');
    final response = await http.get(uri);

    if (response.statusCode == 404) {
      throw Exception('No se encontró ningún Pokémon con ese nombre');
    }
    if (response.statusCode != 200) {
      throw Exception('Error al consultar la API (${response.statusCode})');
    }

    return Pokemon.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }
}
