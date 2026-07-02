import 'dart:convert';
import 'package:http/http.dart' as http;

class NewsPost {
  final String title;
  final String excerpt;
  final String link;
  final String? imageUrl;

  NewsPost({
    required this.title,
    required this.excerpt,
    required this.link,
    required this.imageUrl,
  });

  factory NewsPost.fromJson(Map<String, dynamic> json) {
    String? imageUrl;
    final embedded = json['_embedded'] as Map<String, dynamic>?;
    final media = embedded?['wp:featuredmedia'] as List<dynamic>?;
    if (media != null && media.isNotEmpty) {
      imageUrl = (media.first as Map<String, dynamic>)['source_url'] as String?;
    }

    return NewsPost(
      title: _stripHtml((json['title'] as Map<String, dynamic>)['rendered'] as String),
      excerpt: _stripHtml((json['excerpt'] as Map<String, dynamic>)['rendered'] as String),
      link: json['link'] as String,
      imageUrl: imageUrl,
    );
  }

  static String _stripHtml(String html) {
    final withoutTags = html.replaceAll(RegExp(r'<[^>]*>'), '');
    return withoutTags
        .replaceAll('&#8217;', '’')
        .replaceAll('&#8216;', '‘')
        .replaceAll('&#8220;', '“')
        .replaceAll('&#8221;', '”')
        .replaceAll('&#8230;', '…')
        .replaceAll('&amp;', '&')
        .replaceAll('&nbsp;', ' ')
        .trim();
  }
}

class NewsService {
  Future<List<NewsPost>> getLatestPosts({int count = 3}) async {
    final uri = Uri.https('techcrunch.com', '/wp-json/wp/v2/posts', {
      'per_page': count.toString(),
      '_embed': 'true',
    });
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Error al consultar las noticias (${response.statusCode})');
    }

    final data = jsonDecode(response.body) as List<dynamic>;
    return data.map((item) => NewsPost.fromJson(item as Map<String, dynamic>)).toList();
  }
}
