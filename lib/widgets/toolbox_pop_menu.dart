import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/workshop_theme.dart';

class ToolMenuItem {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const ToolMenuItem({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });
}

/// Caja de herramientas bajo una lámpara de taller: balancea suavemente en
/// reposo y, al tocarla, lanza las herramientas en arco como fichas de neón
/// con una animación pseudo-3D escalonada (escala + inclinación + rebote).
class ToolboxPopMenu extends StatefulWidget {
  final List<ToolMenuItem> items;
  final String toolboxImageUrl;

  const ToolboxPopMenu({
    super.key,
    required this.items,
    required this.toolboxImageUrl,
  });

  @override
  State<ToolboxPopMenu> createState() => _ToolboxPopMenuState();
}

class _ToolboxPopMenuState extends State<ToolboxPopMenu>
    with TickerProviderStateMixin {
  late final AnimationController _popController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 750),
  );

  // Balanceo perpetuo de la caja y pulso de la lámpara.
  late final AnimationController _idleController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..repeat(reverse: true);

  bool _open = false;

  void _toggle() {
    setState(() => _open = !_open);
    if (_open) {
      _popController.forward();
    } else {
      _popController.reverse();
    }
  }

  @override
  void dispose() {
    _popController.dispose();
    _idleController.dispose();
    super.dispose();
  }

  /// Posiciones destino de las fichas.
  /// - Pantallas anchas: arco alrededor de la caja.
  /// - Teléfonos: cuadrícula tipo tablero de taller encima de la caja
  ///   (el arco no cabe y las fichas se solapan).
  List<Offset> _targetPositions(Size size, Offset center, bool compact) {
    final count = widget.items.length;

    if (!compact) {
      final radius = math.min(size.width, size.height) * 0.38;
      const startAngle = math.pi * (1 + 0.12);
      const endAngle = math.pi * (2 - 0.12);
      return List.generate(count, (i) {
        final angle = count == 1
            ? (startAngle + endAngle) / 2
            : startAngle + (endAngle - startAngle) * (i / (count - 1));
        return Offset(
          center.dx + radius * math.cos(angle),
          center.dy + radius * math.sin(angle),
        );
      });
    }

    const perRow = 4;
    final rows = (count / perRow).ceil();
    final slotW = size.width / perRow;
    const rowH = 104.0;
    final gridBottom = center.dy - 170;
    final gridTop = math.max(44.0, gridBottom - (rows - 1) * rowH);

    final targets = <Offset>[];
    for (var i = 0; i < count; i++) {
      final row = i ~/ perRow;
      final isLastRow = row == rows - 1;
      final inRow = isLastRow ? count - perRow * (rows - 1) : perRow;
      final idxInRow = i % perRow;
      final startX = (size.width - inRow * slotW) / 2;
      targets.add(Offset(
        startX + slotW * (idxInRow + 0.5),
        gridTop + row * rowH,
      ));
    }
    return targets;
  }

  @override
  Widget build(BuildContext context) {
    final itemCount = widget.items.length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final compact = size.width < 520;
        final center = Offset(size.width / 2, size.height * 0.62);
        final targets = _targetPositions(size, center, compact);

        return Stack(
          alignment: Alignment.center,
          children: [
            // Halo de la lámpara sobre la caja, latiendo suavemente.
            AnimatedBuilder(
              animation: _idleController,
              builder: (context, _) {
                final pulse = 0.75 + 0.25 * _idleController.value;
                return Positioned(
                  left: center.dx - 210,
                  top: center.dy - 230,
                  child: IgnorePointer(
                    child: Container(
                      width: 420,
                      height: 420,
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          colors: [
                            WorkshopColors.amber.withValues(alpha: 0.20 * pulse),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),

            for (var i = 0; i < itemCount; i++)
              _buildItem(context, i, itemCount, center, targets[i], compact),

            // La caja, colgando bajo la luz con un vaivén sutil.
            AnimatedBuilder(
              animation: _idleController,
              builder: (context, child) {
                final bob = math.sin(_idleController.value * math.pi) * 6;
                return Positioned(
                  left: center.dx - 90,
                  top: center.dy - 90 + bob,
                  child: child!,
                );
              },
              child: GestureDetector(
                onTap: _toggle,
                child: AnimatedScale(
                  scale: _open ? 1.08 : 1.0,
                  duration: const Duration(milliseconds: 200),
                  child: Column(
                    children: [
                      Image.network(
                        widget.toolboxImageUrl,
                        width: 180,
                        height: 140,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => const Icon(
                          Icons.handyman,
                          size: 140,
                          color: WorkshopColors.amber,
                        ),
                      ),
                      const SizedBox(height: 10),
                      AnimatedBuilder(
                        animation: _idleController,
                        builder: (context, _) => Opacity(
                          opacity: 0.55 + 0.45 * _idleController.value,
                          child: Text(
                            _open
                                ? 'Toca para cerrar'
                                : 'Toca la caja de herramientas',
                            style: const TextStyle(
                              color: WorkshopColors.textDim,
                              fontSize: 13,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildItem(
    BuildContext context,
    int index,
    int itemCount,
    Offset center,
    Offset target,
    bool compact,
  ) {
    final beginInterval = (index / (itemCount + 2)).clamp(0.0, 1.0);
    final endInterval = (beginInterval + 0.55).clamp(0.0, 1.0);
    final curved = CurvedAnimation(
      parent: _popController,
      curve: Interval(beginInterval, endInterval, curve: Curves.easeOutBack),
    );

    final item = widget.items[index];
    final tagHalf = compact ? 34.0 : 38.0;

    return AnimatedBuilder(
      animation: curved,
      builder: (context, child) {
        final t = curved.value.clamp(0.0, 1.5);
        final progress = t.clamp(0.0, 1.0);
        final dx = center.dx + (target.dx - center.dx) * progress;
        final dy = center.dy + (target.dy - center.dy) * progress;
        final tilt = (1 - progress) * 0.9;

        return Positioned(
          left: dx - tagHalf,
          top: dy - tagHalf,
          child: Opacity(
            opacity: progress,
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001)
                ..rotateX(tilt)
                ..scaleByDouble(
                  t.clamp(0.0, 1.2),
                  t.clamp(0.0, 1.2),
                  t.clamp(0.0, 1.2),
                  1,
                ),
              child: child,
            ),
          ),
        );
      },
      child: _ToolTag(item: item, onTap: item.onTap, compact: compact),
    );
  }
}

/// Ficha circular de herramienta: disco grafito con anillo y glow de neón.
class _ToolTag extends StatelessWidget {
  final ToolMenuItem item;
  final VoidCallback onTap;
  final bool compact;

  const _ToolTag({
    required this.item,
    required this.onTap,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    final circle = compact ? 54.0 : 62.0;

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: circle,
            height: circle,
            decoration: BoxDecoration(
              color: WorkshopColors.surfaceAlt,
              shape: BoxShape.circle,
              border: Border.all(color: item.color.withValues(alpha: 0.85), width: 1.8),
              boxShadow: [
                BoxShadow(
                  color: item.color.withValues(alpha: 0.5),
                  blurRadius: 20,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Icon(item.icon, color: item.color, size: circle * 0.46),
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: compact ? 86 : 84,
            child: Text(
              item.label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: compact ? 10.5 : 11.5,
                fontWeight: FontWeight.w600,
                color: WorkshopColors.text,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
