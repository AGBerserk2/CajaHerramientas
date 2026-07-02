import 'package:flutter/material.dart';
import 'theme/workshop_theme.dart';
import 'screens/home_screen.dart';
import 'screens/gender_screen.dart';
import 'screens/age_screen.dart';
import 'screens/universities_screen.dart';
import 'screens/weather_screen.dart';
import 'screens/pokemon_screen.dart';
import 'screens/news_screen.dart';
import 'screens/about_screen.dart';

void main() {
  runApp(const ToolboxApp());
}

class ToolboxApp extends StatelessWidget {
  const ToolboxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Caja de Herramientas',
      debugShowCheckedModeBanner: false,
      theme: buildWorkshopTheme(),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/gender': (context) => const GenderScreen(),
        '/age': (context) => const AgeScreen(),
        '/universities': (context) => const UniversitiesScreen(),
        '/weather': (context) => const WeatherScreen(),
        '/pokemon': (context) => const PokemonScreen(),
        '/news': (context) => const NewsScreen(),
        '/about': (context) => const AboutScreen(),
      },
    );
  }
}
