import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/gender_service.dart';
import '../theme/workshop_theme.dart';
import '../widgets/workshop_widgets.dart';

class GenderScreen extends StatefulWidget {
  const GenderScreen({super.key});

  @override
  State<GenderScreen> createState() => _GenderScreenState();
}

class _GenderScreenState extends State<GenderScreen> {
  final _controller = TextEditingController();
  final _service = GenderService();

  bool _loading = false;
  String? _error;
  GenderResult? _result;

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
      final result = await _service.predictGender(name);
      setState(() => _result = result);
    } catch (e) {
      setState(() => _error = 'No se pudo predecir el género. Intenta de nuevo.');
    } finally {
      setState(() => _loading = false);
    }
  }

  Color _neonColor() {
    switch (_result?.gender) {
      case 'male':
        return WorkshopColors.neonBlue;
      case 'female':
        return WorkshopColors.neonPink;
      default:
        return WorkshopColors.textDim;
    }
  }

  IconData _genderIcon() {
    switch (_result?.gender) {
      case 'male':
        return Icons.male;
      case 'female':
        return Icons.female;
      default:
        return Icons.question_mark;
    }
  }

  String _genderLabel() {
    switch (_result?.gender) {
      case 'male':
        return 'Masculino';
      case 'female':
        return 'Femenino';
      default:
        return 'Género desconocido';
    }
  }

  @override
  Widget build(BuildContext context) {
    final neon = _neonColor();

    return Scaffold(
      appBar: AppBar(title: const Text('Predicción de género')),
      body: WorkshopBackground(
        glowColor: _result != null ? neon : WorkshopColors.amber,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              TextField(
                controller: _controller,
                decoration: const InputDecoration(
                  labelText: 'Nombre',
                ),
                onSubmitted: (_) => _predict(),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loading ? null : _predict,
                child: const Text('Predecir género'),
              ),
              const SizedBox(height: 32),
              if (_loading) const CircularProgressIndicator(),
              if (_error != null) ErrorPanel(_error!),
              if (_result != null)
                Expanded(
                  child: Center(
                    child: ResultReveal(
                      child: WorkshopCard(
                        glowColor: neon,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 28,
                          vertical: 32,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            GlowCircleIcon(
                              icon: _genderIcon(),
                              color: neon,
                            ),
                            const SizedBox(height: 20),
                            Text(
                              _result!.name,
                              textAlign: TextAlign.center,
                              style: workshopDisplay(fontSize: 30),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _genderLabel(),
                              style: GoogleFonts.inter(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: neon,
                              ),
                            ),
                            if (_result!.probability != null) ...[
                              const SizedBox(height: 16),
                              NeonChip(
                                label:
                                    '${(_result!.probability! * 100).toStringAsFixed(0)}% seguro',
                                color: neon,
                                icon: Icons.speed,
                              ),
                            ],
                          ],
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
