import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/weather_service.dart';
import '../theme/workshop_theme.dart';
import '../widgets/workshop_widgets.dart';

const _diasSemana = [
  'lunes',
  'martes',
  'miércoles',
  'jueves',
  'viernes',
  'sábado',
  'domingo',
];

const _meses = [
  'enero',
  'febrero',
  'marzo',
  'abril',
  'mayo',
  'junio',
  'julio',
  'agosto',
  'septiembre',
  'octubre',
  'noviembre',
  'diciembre',
];

String _formatFechaEspanol(DateTime date) {
  final dia = _diasSemana[date.weekday - 1];
  final mes = _meses[date.month - 1];
  return '$dia ${date.day} de $mes de ${date.year}';
}

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final _service = WeatherService();

  bool _loading = true;
  String? _error;
  WeatherResult? _weather;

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
      final result = await _service.getSantoDomingoWeather();
      setState(() => _weather = result);
    } catch (e) {
      setState(() => _error = 'No se pudo obtener el clima. Verifica tu conexión.');
    } finally {
      setState(() => _loading = false);
    }
  }

  Widget _miniGauge({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return WorkshopCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: WorkshopColors.amber, size: 24),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(color: WorkshopColors.textDim, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(value, style: workshopMono(fontSize: 18)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final description = _weather != null ? describeWeatherCode(_weather!.weatherCode) : null;
    final today = _formatFechaEspanol(DateTime.now());
    final updatedAt = _weather != null
        ? '${_weather!.time.hour.toString().padLeft(2, '0')}:${_weather!.time.minute.toString().padLeft(2, '0')}'
        : '--:--';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Clima en RD'),
        actions: [
          IconButton(onPressed: _loading ? null : _load, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: WorkshopBackground(
        glowColor: WorkshopColors.amber,
        child: Center(
          child: _loading
              ? const CircularProgressIndicator()
              : _error != null
                  ? Padding(
                      padding: const EdgeInsets.all(24),
                      child: ErrorPanel(_error!),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: ResultReveal(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Santo Domingo',
                              style: workshopDisplay(fontSize: 34),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'República Dominicana',
                              style: TextStyle(color: WorkshopColors.textDim),
                              textAlign: TextAlign.center,
                            ),
                            Text(
                              today,
                              style: const TextStyle(color: WorkshopColors.textDim),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 28),
                            GlowCircleIcon(
                              icon: description?.icon ?? Icons.help_outline,
                              color: WorkshopColors.amber,
                              size: 120,
                            ),
                            const SizedBox(height: 24),
                            CountUpNumber(
                              value: _weather?.temperature ?? 0,
                              decimals: 1,
                              suffix: ' °C',
                              fontSize: 76,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              description?.text ?? 'Desconocido',
                              style: GoogleFonts.inter(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: WorkshopColors.text,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 28),
                            Row(
                              children: [
                                Expanded(
                                  child: _miniGauge(
                                    icon: Icons.air,
                                    label: 'Viento',
                                    value:
                                        '${_weather?.windSpeed.toStringAsFixed(1) ?? '--'} km/h',
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: _miniGauge(
                                    icon: Icons.schedule,
                                    label: 'Actualizado',
                                    value: updatedAt,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
        ),
      ),
    );
  }
}
