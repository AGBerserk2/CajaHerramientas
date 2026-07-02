import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Paleta "Taller Nocturno": taller mecánico de noche iluminado por una
/// lámpara ámbar. Fondos carbón, superficies grafito y acentos neón.
class WorkshopColors {
  static const background = Color(0xFF0E0E10);
  static const backgroundDeep = Color(0xFF16161B);
  static const surface = Color(0xFF1C1C21);
  static const surfaceAlt = Color(0xFF25252C);
  static const amber = Color(0xFFFFB300);
  static const deepOrange = Color(0xFFFF6E40);
  static const text = Color(0xFFEDEDED);
  static const textDim = Color(0xFF9E9EA7);

  // Neones para resultados y fichas de herramientas sobre fondo oscuro.
  static const neonBlue = Color(0xFF4FC3F7);
  static const neonPink = Color(0xFFFF6EC7);
  static const neonGreen = Color(0xFF69F0AE);
  static const neonPurple = Color(0xFFB388FF);
  static const neonRed = Color(0xFFFF5252);
  static const neonGold = Color(0xFFFFD180);
}

/// Titulares industriales (Bebas Neue solo tiene mayúsculas: cualquier
/// texto se renderiza en caps, no hace falta escribirlo en mayúsculas).
TextStyle workshopDisplay({
  double fontSize = 28,
  Color color = WorkshopColors.text,
  double letterSpacing = 2,
}) {
  return GoogleFonts.bebasNeue(
    fontSize: fontSize,
    color: color,
    letterSpacing: letterSpacing,
  );
}

/// Números de instrumento (temperatura, edad, stats).
TextStyle workshopMono({
  double fontSize = 16,
  Color color = WorkshopColors.amber,
  FontWeight fontWeight = FontWeight.w700,
}) {
  return GoogleFonts.jetBrainsMono(
    fontSize: fontSize,
    color: color,
    fontWeight: fontWeight,
  );
}

class _FadeSlideTransitionsBuilder extends PageTransitionsBuilder {
  const _FadeSlideTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.05),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}

ThemeData buildWorkshopTheme() {
  final base = ThemeData(brightness: Brightness.dark, useMaterial3: true);
  final textTheme = GoogleFonts.interTextTheme(base.textTheme).copyWith(
    displayLarge: workshopDisplay(fontSize: 48),
    displayMedium: workshopDisplay(fontSize: 40),
    displaySmall: workshopDisplay(fontSize: 34),
    headlineLarge: workshopDisplay(fontSize: 32),
    headlineMedium: workshopDisplay(fontSize: 28),
    headlineSmall: workshopDisplay(fontSize: 24),
  );

  return base.copyWith(
    scaffoldBackgroundColor: WorkshopColors.background,
    colorScheme: const ColorScheme.dark(
      primary: WorkshopColors.amber,
      onPrimary: Color(0xFF1A1400),
      secondary: WorkshopColors.deepOrange,
      onSecondary: Color(0xFF200A00),
      surface: WorkshopColors.surface,
      onSurface: WorkshopColors.text,
      error: WorkshopColors.deepOrange,
    ),
    textTheme: textTheme,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: workshopDisplay(fontSize: 26, letterSpacing: 3),
      iconTheme: const IconThemeData(color: WorkshopColors.amber),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: WorkshopColors.amber,
        foregroundColor: const Color(0xFF1A1400),
        elevation: 8,
        shadowColor: WorkshopColors.amber.withValues(alpha: 0.55),
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 15),
        shape: const StadiumBorder(),
        textStyle: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 15),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: WorkshopColors.amber,
        textStyle: GoogleFonts.inter(fontWeight: FontWeight.w700, letterSpacing: 0.5),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: WorkshopColors.surface,
      labelStyle: const TextStyle(color: WorkshopColors.textDim),
      floatingLabelStyle: const TextStyle(color: WorkshopColors.amber),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: WorkshopColors.surfaceAlt),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: WorkshopColors.amber, width: 1.6),
      ),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: WorkshopColors.amber,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: WorkshopColors.surfaceAlt,
      contentTextStyle: GoogleFonts.inter(color: WorkshopColors.text),
      behavior: SnackBarBehavior.floating,
    ),
    dividerTheme: DividerThemeData(
      color: WorkshopColors.amber.withValues(alpha: 0.15),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: _FadeSlideTransitionsBuilder(),
        TargetPlatform.iOS: _FadeSlideTransitionsBuilder(),
        TargetPlatform.macOS: _FadeSlideTransitionsBuilder(),
        TargetPlatform.windows: _FadeSlideTransitionsBuilder(),
        TargetPlatform.linux: _FadeSlideTransitionsBuilder(),
      },
    ),
  );
}
