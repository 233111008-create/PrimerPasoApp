import 'package:flutter/material.dart';

import 'core_theme.dart';
import 'servicios_screen.dart';

class _SeccionConsejos {
  final IconData icono;
  final String titulo;
  final List<String> puntos;

  const _SeccionConsejos(this.icono, this.titulo, this.puntos);
}

/// Consejos básicos para postularse a una vacante, beca o práctica.
class ConsejosScreen extends StatelessWidget {
  const ConsejosScreen({super.key});

  static const List<_SeccionConsejos> _secciones = [
    _SeccionConsejos(Icons.search, 'Antes de postularte', [
      'Lee la descripción completa y revisa que cumplas con la mayoría de los requisitos.',
      'Anota la fecha límite y no lo dejes para el último día.',
      'Investiga a qué se dedica la empresa u organización.',
    ]),
    _SeccionConsejos(Icons.description_outlined, 'Tu CV', [
      'Que ocupe una o dos páginas, con tus datos de contacto al día.',
      'Si aún no tienes experiencia, incluye proyectos escolares, servicio social o voluntariado.',
      'Adáptalo a cada vacante y revisa la ortografía antes de enviarlo.',
    ]),
    _SeccionConsejos(Icons.record_voice_over_outlined, 'En la entrevista', [
      'Llega 10 minutos antes o conéctate con tiempo si es en línea.',
      'Prepara ejemplos concretos de lo que has logrado y cómo resolviste problemas.',
      'Lleva una o dos preguntas sobre el puesto o el equipo.',
    ]),
    _SeccionConsejos(Icons.school_outlined, 'Si es una beca', [
      'Junta tus documentos con tiempo: constancia de estudios, identificación y comprobantes.',
      'En la carta de motivos explica tu meta y cómo te ayudaría la beca.',
    ]),
    _SeccionConsejos(Icons.mark_email_read_outlined, 'Después de postularte', [
      'Envía un mensaje breve de agradecimiento después de la entrevista.',
      'Si no tienes respuesta en una o dos semanas, da seguimiento con cortesía.',
      'Lleva una lista de dónde te postulaste y en qué fecha.',
    ]),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Consejos')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Text(
            'Consejos para postularte',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Lo básico para llegar preparado a tu primera vacante, beca o práctica.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.lg),
          for (final s in _secciones) _TarjetaConsejos(seccion: s),
          const SizedBox(height: AppSpacing.sm),
          const _InvitacionTienda(),
        ],
      ),
    );
  }
}

class _TarjetaConsejos extends StatelessWidget {
  final _SeccionConsejos seccion;

  const _TarjetaConsejos({required this.seccion});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: AppColors.sombra,
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primario.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(seccion.icono, color: AppColors.primario),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  seccion.titulo,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final punto in seccion.puntos)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.check_circle_outline,
                      size: 18,
                      color: AppColors.beca,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      punto,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.35,
                        color: AppColors.textoPrincipal,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _InvitacionTienda extends StatelessWidget {
  const _InvitacionTienda();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primario,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '¿Quieres ayuda personalizada?',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          const Text(
            'Revisa tu CV con un asesor o practica una entrevista antes de la real.',
            style: TextStyle(color: Colors.white70, height: 1.4),
          ),
          const SizedBox(height: AppSpacing.md),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.primario,
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ServiciosScreen(),
                ),
              );
            },
            icon: const Icon(Icons.storefront_outlined),
            label: const Text('Ver servicios'),
          ),
        ],
      ),
    );
  }
}
