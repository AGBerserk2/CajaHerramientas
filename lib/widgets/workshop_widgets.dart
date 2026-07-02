import 'package:flutter/material.dart';
import '../theme/workshop_theme.dart';

/// Fondo estándar de todas las pantallas: gradiente carbón vertical con un
/// resplandor radial opcional (la "lámpara del taller") detrás del contenido.
class WorkshopBackground extends StatelessWidget {
  final Widget child;
  final Color? glowColor;
  final Alignment glowAlignment;

  const WorkshopBackground({
    super.key,
    required this.child,
    this.glowColor,
    this.glowAlignment = const Alignment(0, -0.4),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [WorkshopColors.background, WorkshopColors.backgroundDeep],
        ),
      ),
      child: Stack(
        children: [
          if (glowColor != null)
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 600),
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: glowAlignment,
                      radius: 0.9,
                      colors: [
                        glowColor!.withValues(alpha: 0.16),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          child,
        ],
      ),
    );
  }
}

/// Tarjeta oscura con borde y resplandor sutil del color indicado.
class WorkshopCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color glowColor;

  const WorkshopCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.glowColor = WorkshopColors.amber,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: WorkshopColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: glowColor.withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(
            color: glowColor.withValues(alpha: 0.14),
            blurRadius: 24,
            spreadRadius: 1,
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Ícono circular con anillo y resplandor de neón.
class GlowCircleIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;

  const GlowCircleIcon({
    super.key,
    required this.icon,
    required this.color,
    this.size = 104,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: WorkshopColors.surfaceAlt,
        shape: BoxShape.circle,
        border: Border.all(color: color.withValues(alpha: 0.8), width: 2),
        boxShadow: [
          BoxShadow(color: color.withValues(alpha: 0.45), blurRadius: 28, spreadRadius: 2),
        ],
      ),
      child: Icon(icon, color: color, size: size * 0.5),
    );
  }
}

/// Número grande estilo instrumento de medición, con brillo.
class InstrumentText extends StatelessWidget {
  final String text;
  final double fontSize;
  final Color color;

  const InstrumentText(
    this.text, {
    super.key,
    this.fontSize = 56,
    this.color = WorkshopColors.amber,
  });

  @override
  Widget build(BuildContext context) {
    // FittedBox: en pantallas angostas el número se encoge en vez de
    // partirse en dos líneas.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        text,
        maxLines: 1,
        textAlign: TextAlign.center,
        style: workshopMono(fontSize: fontSize, color: color).copyWith(
          shadows: [
            Shadow(color: color.withValues(alpha: 0.6), blurRadius: 18),
          ],
        ),
      ),
    );
  }
}

/// Número que cuenta desde 0 hasta [value] al aparecer (efecto odómetro).
class CountUpNumber extends StatelessWidget {
  final num value;
  final int decimals;
  final String suffix;
  final double fontSize;
  final Color color;
  final Duration duration;

  const CountUpNumber({
    super.key,
    required this.value,
    this.decimals = 0,
    this.suffix = '',
    this.fontSize = 64,
    this.color = WorkshopColors.amber,
    this.duration = const Duration(milliseconds: 1100),
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.toDouble()),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, animated, _) {
        return InstrumentText(
          '${animated.toStringAsFixed(decimals)}$suffix',
          fontSize: fontSize,
          color: color,
        );
      },
    );
  }
}

/// Hace aparecer su contenido con fade + escala + deslizamiento hacia arriba.
class ResultReveal extends StatelessWidget {
  final Widget child;

  const ResultReveal({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 550),
      curve: Curves.easeOutCubic,
      builder: (context, t, c) {
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, 26 * (1 - t)),
            child: Transform.scale(scale: 0.92 + 0.08 * t, child: c),
          ),
        );
      },
      child: child,
    );
  }
}

/// Pastilla oscura con borde de color (habilidades, dominios, datos cortos).
class NeonChip extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;

  const NeonChip({
    super.key,
    required this.label,
    this.color = WorkshopColors.amber,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: WorkshopColors.surfaceAlt,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 15, color: color),
            const SizedBox(width: 6),
          ],
          Text(label, style: workshopMono(fontSize: 13, color: color)),
        ],
      ),
    );
  }
}

/// Mensaje de error estilizado (naranja sobre tarjeta oscura).
class ErrorPanel extends StatelessWidget {
  final String message;

  const ErrorPanel(this.message, {super.key});

  @override
  Widget build(BuildContext context) {
    return WorkshopCard(
      glowColor: WorkshopColors.deepOrange,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: WorkshopColors.deepOrange),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: WorkshopColors.deepOrange),
            ),
          ),
        ],
      ),
    );
  }
}
