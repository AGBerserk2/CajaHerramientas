import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/news_service.dart';
import '../theme/workshop_theme.dart';
import '../widgets/workshop_widgets.dart';

class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  final _service = NewsService();

  bool _loading = true;
  String? _error;
  List<NewsPost>? _posts;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final posts = await _service.getLatestPosts(count: 3);
      setState(() => _posts = posts);
    } catch (e) {
      setState(() => _error = 'No se pudieron cargar las noticias.');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _openLink(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo abrir el enlace')),
        );
      }
    }
  }

  TextStyle get _headlineStyle => GoogleFonts.inter(
        fontWeight: FontWeight.w700,
        fontSize: 16,
        color: Colors.white,
        height: 1.3,
        shadows: const [
          Shadow(color: Colors.black, blurRadius: 8, offset: Offset(0, 1)),
        ],
      );

  Widget _buildPostCard(NewsPost post) {
    final hasImage = post.imageUrl != null;

    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: WorkshopColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: WorkshopColors.neonPurple.withValues(alpha: 0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: WorkshopColors.neonPurple.withValues(alpha: 0.12),
            blurRadius: 22,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasImage)
            Stack(
              children: [
                Image.network(
                  post.imageUrl!,
                  height: 190,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 190,
                    width: double.infinity,
                    color: WorkshopColors.surfaceAlt,
                    child: const Icon(
                      Icons.image_not_supported_outlined,
                      color: WorkshopColors.textDim,
                      size: 40,
                    ),
                  ),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          WorkshopColors.background.withValues(alpha: 0.95),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 12,
                  child: Text(post.title, style: _headlineStyle),
                ),
              ],
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!hasImage) ...[
                  Text(post.title, style: _headlineStyle),
                  const SizedBox(height: 8),
                ],
                Text(
                  post.excerpt,
                  style: const TextStyle(
                    color: WorkshopColors.textDim,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () => _openLink(post.link),
                    icon: const Icon(Icons.open_in_new, size: 16),
                    label: const Text('VISITAR'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Noticias (TechCrunch)'),
        actions: [
          IconButton(onPressed: _loading ? null : _load, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: WorkshopBackground(
        glowColor: WorkshopColors.neonPurple,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: ErrorPanel(_error!),
                    ),
                  )
                : ResultReveal(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _posts!.length,
                      itemBuilder: (context, index) =>
                          _buildPostCard(_posts![index]),
                    ),
                  ),
      ),
    );
  }
}
