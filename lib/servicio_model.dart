import 'package:flutter/material.dart';

import 'core_theme.dart';

const List<String> categoriasServicio = ['Documentos', 'Entrevistas', 'Cursos'];

/// Servicio de preparación que se vende en la tienda de la app
/// (revisión de CV, simulacros de entrevista, cursos cortos).
/// Es el "producto" del carrito: tiene id, nombre y precio.
class Servicio {
  final String id;
  final String nombre;
  final String categoria;
  final String descripcion;
  final String duracion;
  final double precio;
  final IconData icono;
  final List<String> incluye;

  const Servicio({
    required this.id,
    required this.nombre,
    required this.categoria,
    required this.descripcion,
    required this.duracion,
    required this.precio,
    required this.icono,
    required this.incluye,
  });

  /// Precio listo para mostrar, ej. "$149".
  String get precioTexto => '\$${precio.toStringAsFixed(0)}';

  /// Color según la categoría (reutiliza los colores del tema).
  Color get color {
    if (categoria == 'Entrevistas') return AppColors.beca;
    if (categoria == 'Cursos') return AppColors.practica;
    return AppColors.vacante;
  }
}
