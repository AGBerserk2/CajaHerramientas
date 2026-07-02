import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/workshop_theme.dart';
import '../widgets/workshop_widgets.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  Widget _contactRow({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: WorkshopColors.surfaceAlt,
            shape: BoxShape.circle,
            border: Border.all(
              color: WorkshopColors.amber.withValues(alpha: 0.6),
            ),
          ),
          child: Icon(
            icon,
            size: 18,
            color: WorkshopColors.amber,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: WorkshopColors.text,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: WorkshopColors.textDim,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Acerca de')),
      body: WorkshopBackground(
        glowColor: WorkshopColors.neonGold,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: ResultReveal(
                child: WorkshopCard(
                  glowColor: WorkshopColors.neonGold,
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: WorkshopColors.amber,
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: WorkshopColors.amber.withValues(alpha: 0.45),
                              blurRadius: 28,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: const CircleAvatar(
                          radius: 60,
                          backgroundColor: WorkshopColors.surfaceAlt,
                          backgroundImage: AssetImage('assets/images/profile.jpg'),
                        ),
                      ),
                      const SizedBox(height: 22),
                      Text(
                        'Tu Nombre Aquí',
                        textAlign: TextAlign.center,
                        style: workshopDisplay(fontSize: 30),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Estudiante de Desarrollo de Software - ITLA',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: WorkshopColors.textDim,
                        ),
                      ),
                      const SizedBox(height: 22),
                      const Divider(),
                      const SizedBox(height: 20),
                      _contactRow(
                        icon: Icons.email,
                        title: 'Correo',
                        // TODO: reemplazar por tu correo de contacto para trabajos
                        subtitle: 'angelgv2210@gmail.com',
                      ),
                      const SizedBox(height: 16),
                      _contactRow(
                        icon: Icons.phone,
                        title: 'Teléfono',
                        subtitle: '+1 (829) 661-8224',
                      ),
                      const SizedBox(height: 16),
                      _contactRow(
                        icon: Icons.code,
                        title: 'Disponible para',
                        subtitle: 'Proyectos de desarrollo de software de alta calidad',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
