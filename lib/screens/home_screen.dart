import 'package:flutter/material.dart';
import '../theme/workshop_theme.dart';
import '../widgets/toolbox_pop_menu.dart';
import '../widgets/workshop_widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const _toolboxImageUrl =
      'https://upload.wikimedia.org/wikipedia/commons/4/44/Toolbox_icon_transparent_background.png';

  @override
  Widget build(BuildContext context) {
    final items = [
      ToolMenuItem(
        icon: Icons.wc,
        label: 'Género',
        color: WorkshopColors.neonPink,
        onTap: () => Navigator.pushNamed(context, '/gender'),
      ),
      ToolMenuItem(
        icon: Icons.cake,
        label: 'Edad',
        color: WorkshopColors.neonGreen,
        onTap: () => Navigator.pushNamed(context, '/age'),
      ),
      ToolMenuItem(
        icon: Icons.school,
        label: 'Universidades',
        color: WorkshopColors.neonBlue,
        onTap: () => Navigator.pushNamed(context, '/universities'),
      ),
      ToolMenuItem(
        icon: Icons.wb_sunny,
        label: 'Clima RD',
        color: WorkshopColors.amber,
        onTap: () => Navigator.pushNamed(context, '/weather'),
      ),
      ToolMenuItem(
        icon: Icons.catching_pokemon,
        label: 'Pokémon',
        color: WorkshopColors.neonRed,
        onTap: () => Navigator.pushNamed(context, '/pokemon'),
      ),
      ToolMenuItem(
        icon: Icons.newspaper,
        label: 'Noticias',
        color: WorkshopColors.neonPurple,
        onTap: () => Navigator.pushNamed(context, '/news'),
      ),
      ToolMenuItem(
        icon: Icons.info,
        label: 'Acerca de',
        color: WorkshopColors.neonGold,
        onTap: () => Navigator.pushNamed(context, '/about'),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Caja de Herramientas'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: Center(
            child: Container(
              width: 68,
              height: 3,
              decoration: BoxDecoration(
                color: WorkshopColors.amber,
                borderRadius: BorderRadius.circular(2),
                boxShadow: [
                  BoxShadow(
                    color: WorkshopColors.amber.withValues(alpha: 0.7),
                    blurRadius: 10,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: WorkshopBackground(
        child: ToolboxPopMenu(
          toolboxImageUrl: _toolboxImageUrl,
          items: items,
        ),
      ),
    );
  }
}
