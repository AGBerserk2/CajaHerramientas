import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/university_service.dart';
import '../theme/workshop_theme.dart';
import '../widgets/workshop_widgets.dart';

class UniversitiesScreen extends StatefulWidget {
  const UniversitiesScreen({super.key});

  @override
  State<UniversitiesScreen> createState() => _UniversitiesScreenState();
}

class _UniversitiesScreenState extends State<UniversitiesScreen> {
  final _controller = TextEditingController();
  final _service = UniversityService();

  bool _loading = false;
  String? _error;
  List<University>? _universities;

  Future<void> _search() async {
    final country = _controller.text.trim();
    if (country.isEmpty) {
      setState(() => _error = 'Escribe el nombre de un país en inglés');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
      _universities = null;
    });

    try {
      final results = await _service.getUniversities(country);
      if (results.isEmpty) {
        setState(() => _error = 'No se encontraron universidades para "$country"');
      } else {
        setState(() => _universities = results);
      }
    } catch (e) {
      setState(() => _error = 'No se pudo obtener la lista de universidades.');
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

  Widget _buildUniversityCard(University u) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: WorkshopCard(
        glowColor: WorkshopColors.neonBlue,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    u.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: WorkshopColors.text,
                    ),
                  ),
                  const SizedBox(height: 8),
                  NeonChip(
                    label: u.domain,
                    color: WorkshopColors.neonBlue,
                    icon: Icons.language,
                  ),
                ],
              ),
            ),
            if (u.webPage.isNotEmpty) ...[
              const SizedBox(width: 8),
              TextButton(
                onPressed: () => _openLink(u.webPage),
                child: const Text('VISITAR'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Universidades por país')),
      body: WorkshopBackground(
        glowColor: WorkshopColors.neonBlue,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                controller: _controller,
                decoration: const InputDecoration(
                  labelText: 'País (en inglés, ej. Dominican Republic)',
                ),
                onSubmitted: (_) => _search(),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loading ? null : _search,
                child: const Text('Buscar universidades'),
              ),
              const SizedBox(height: 16),
              if (_loading) const CircularProgressIndicator(),
              if (_error != null) ErrorPanel(_error!),
              if (_universities != null) ...[
                Text(
                  '${_universities!.length} universidades encontradas',
                  style: workshopMono(
                    fontSize: 13,
                    color: WorkshopColors.textDim,
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ResultReveal(
                    child: ListView.builder(
                      itemCount: _universities!.length,
                      itemBuilder: (context, index) {
                        return _buildUniversityCard(_universities![index]);
                      },
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
