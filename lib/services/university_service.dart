import 'dart:convert';
import 'package:http/http.dart' as http;

class University {
  final String name;
  final String domain;
  final String webPage;

  University({required this.name, required this.domain, required this.webPage});

  factory University.fromJson(Map<String, dynamic> json) {
    final domains = json['domains'] as List<dynamic>?;
    final pages = json['web_pages'] as List<dynamic>?;
    return University(
      name: json['name'] as String? ?? 'Sin nombre',
      domain: (domains != null && domains.isNotEmpty) ? domains.first as String : 'N/A',
      webPage: (pages != null && pages.isNotEmpty) ? pages.first as String : '',
    );
  }
}

class UniversityService {
  Future<List<University>> getUniversities(String country) async {
    final uri = Uri.https('adamix.net', '/proxy.php', {'country': country});
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Error al consultar la API (${response.statusCode})');
    }

    final data = jsonDecode(response.body) as List<dynamic>;
    return data
        .map((item) => University.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
