import 'package:flutter/material.dart';
import '../services/age_service.dart';
import '../theme/workshop_theme.dart';
import '../widgets/workshop_widgets.dart';

class AgeScreen extends StatefulWidget {
  const AgeScreen({super.key});

  @override
  State<AgeScreen> createState() => _AgeScreenState();
}

class _AgeScreenState extends State<AgeScreen> {
  final _controller = TextEditingController();
  final _service = AgeService();

  bool _loading = false;
  String? _error;
  AgeResult? _result;

  Future<void> _predict() async {
    final name = _controller.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Escribe un nombre primero');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
      _result = null;
    });

    try {
      final result = await _service.predictAge(name);
      setState(() => _result = result);
    } catch (e) {
      setState(() => _error = 'No se pudo predecir la edad. Intenta de nuevo.');
    } finally {
      setState(() => _loading = false);
    }
  }

  ({IconData icon, String message, Color color}) _categoryInfo(AgeCategory category) {
    switch (category) {
      case AgeCategory.joven:
        return (
          icon: Icons.child_care,
          message: 'Es joven',
          color: WorkshopColors.neonGreen,
        );
      case AgeCategory.adulto:
        return (
          icon: Icons.person,
          message: 'Es adulto',
          color: WorkshopColors.amber,
        );
      case AgeCategory.anciano:
        return (
          icon: Icons.elderly,
          message: 'Es anciano',
          color: WorkshopColors.neonPurple,
        );
      case AgeCategory.desconocido:
        return (
          icon: Icons.question_mark,
          message: 'Edad desconocida',
          color: WorkshopColors.textDim,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final category = _result != null ? categorizeAge(_result!.age) : null;
    final info = category != null ? _categoryInfo(category) : null;

    return Scaffold(
      appBar: AppBar(title: const Text('Predicción de edad')),
      body: WorkshopBackground(
        glowColor: info?.color,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              TextField(
                controller: _controller,
                decoration: const InputDecoration(
                  labelText: 'Nombre',
                  border: OutlineInputBorder(),
                ),
                onSubmitted: (_) => _predict(),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loading ? null : _predict,
                child: const Text('Predecir edad'),
              ),
              const SizedBox(height: 32),
              if (_loading) const CircularProgressIndicator(),
              if (_error != null) ErrorPanel(_error!),
              if (_result != null && info != null)
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: ResultReveal(
                        child: WorkshopCard(
                          glowColor: info.color,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 28,
                            vertical: 32,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              GlowCircleIcon(icon: info.icon, color: info.color),
                              const SizedBox(height: 20),
                              Text(
                                _result!.name,
                                textAlign: TextAlign.center,
                                style: workshopDisplay(fontSize: 28),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                info.message,
                                style: TextStyle(fontSize: 18, color: info.color),
                              ),
                              const SizedBox(height: 20),
                              if (_result!.age != null) ...[
                                CountUpNumber(
                                  value: _result!.age!,
                                  fontSize: 72,
                                  color: info.color,
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'años estimados',
                                  style: TextStyle(color: WorkshopColors.textDim),
                                ),
                              ] else
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 14,
                                  ),
                                  decoration: BoxDecoration(
                                    color: WorkshopColors.surfaceAlt,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: WorkshopColors.textDim
                                          .withValues(alpha: 0.4),
                                    ),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.info_outline,
                                        color: WorkshopColors.textDim,
                                        size: 20,
                                      ),
                                      SizedBox(width: 10),
                                      Flexible(
                                        child: Text(
                                          'No hay suficientes datos para estimar la edad',
                                          style: TextStyle(
                                            color: WorkshopColors.textDim,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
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
