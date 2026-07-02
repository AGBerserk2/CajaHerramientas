import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import '../services/pokemon_service.dart';
import '../theme/workshop_theme.dart';
import '../widgets/workshop_widgets.dart';

class PokemonScreen extends StatefulWidget {
  const PokemonScreen({super.key});

  @override
  State<PokemonScreen> createState() => _PokemonScreenState();
}

class _PokemonScreenState extends State<PokemonScreen> {
  final _controller = TextEditingController();
  final _service = PokemonService();
  final _audioPlayer = AudioPlayer();

  bool _loading = false;
  String? _error;
  Pokemon? _pokemon;

  Future<void> _search() async {
    final name = _controller.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Escribe el nombre de un Pokémon');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
      _pokemon = null;
    });

    try {
      final result = await _service.getPokemon(name);
      setState(() => _pokemon = result);
    } catch (e) {
      setState(() => _error = 'No se encontró ese Pokémon. Verifica el nombre.');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _playCry() async {
    final cryUrl = _pokemon?.cryUrl;
    if (cryUrl == null) return;
    await _audioPlayer.play(UrlSource(cryUrl));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buscador de Pokémon')),
      body: WorkshopBackground(
        glowColor: WorkshopColors.neonRed,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              TextField(
                controller: _controller,
                decoration: const InputDecoration(
                  labelText: 'Nombre del Pokémon (ej. pikachu)',
                  prefixIcon: Icon(Icons.catching_pokemon,
                      color: WorkshopColors.neonRed),
                ),
                onSubmitted: (_) => _search(),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loading ? null : _search,
                child: const Text('Buscar'),
              ),
              const SizedBox(height: 16),
              if (_loading) const CircularProgressIndicator(),
              if (_error != null) ErrorPanel(_error!),
              if (_pokemon != null)
                Expanded(
                  child: SingleChildScrollView(
                    child: ResultReveal(
                      child: WorkshopCard(
                        glowColor: WorkshopColors.neonRed,
                        child: Column(
                          children: [
                            Container(
                              width: 150,
                              height: 150,
                              decoration: BoxDecoration(
                                color: WorkshopColors.surfaceAlt,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: WorkshopColors.neonRed
                                      .withValues(alpha: 0.8),
                                  width: 2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: WorkshopColors.neonRed
                                        .withValues(alpha: 0.45),
                                    blurRadius: 28,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: _pokemon!.spriteUrl != null
                                  ? Image.network(
                                      _pokemon!.spriteUrl!,
                                      height: 120,
                                      width: 120,
                                    )
                                  : const Icon(
                                      Icons.catching_pokemon,
                                      color: WorkshopColors.neonRed,
                                      size: 72,
                                    ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _pokemon!.name,
                              textAlign: TextAlign.center,
                              style: workshopDisplay(fontSize: 34),
                            ),
                            const SizedBox(height: 12),
                            NeonChip(
                              label: 'EXP BASE: ${_pokemon!.baseExperience}',
                              color: WorkshopColors.amber,
                              icon: Icons.bolt,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Habilidades',
                              style: workshopMono(
                                fontSize: 12,
                                color: WorkshopColors.textDim,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              alignment: WrapAlignment.center,
                              children: [
                                for (final ability in _pokemon!.abilities)
                                  NeonChip(
                                    label: ability,
                                    color: WorkshopColors.neonBlue,
                                    icon: Icons.star,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            if (_pokemon!.cryUrl != null)
                              ElevatedButton.icon(
                                onPressed: _playCry,
                                icon: const Icon(Icons.volume_up),
                                label: const Text('REPRODUCIR SONIDO'),
                              ),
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
    _audioPlayer.dispose();
    super.dispose();
  }
}
