import 'package:flutter/material.dart';

import 'core_theme.dart';
import 'iconos_catalogo.dart';

const List<String> categoriasServicio = ['Documentos', 'Entrevistas', 'Cursos'];

/// Servicio de preparación que se vende en la tienda de la app
/// (revisión de CV, simulacros de entrevista, cursos cortos).
/// Es el "producto" del carrito: tiene id, nombre y precio.
/// Se guarda en la colección `Servicio` de Firestore.
class Servicio {
  final String id;
  final String nombre;
  final String categoria;
  final String descripcion;
  final String duracion;
  final double precio;
  final String iconoClave; // clave de catalogoIconos
  final List<String> incluye;

  const Servicio({
    required this.id,
    required this.nombre,
    required this.categoria,
    required this.descripcion,
    required this.duracion,
    required this.precio,
    required this.iconoClave,
    required this.incluye,
  });

  /// Ícono que corresponde a la clave guardada.
  IconData get icono => iconoDeClave(iconoClave);

  /// Precio listo para mostrar, ej. "$149".
  String get precioTexto => '\$${precio.toStringAsFixed(0)}';

  /// Color según la categoría (reutiliza los colores del tema).
  Color get color {
    if (categoria == 'Entrevistas') return AppColors.beca;
    if (categoria == 'Cursos') return AppColors.practica;
    return AppColors.vacante;
  }

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'categoria': categoria,
      'descripcion': descripcion,
      'duracion': duracion,
      'precio': precio,
      'iconoClave': iconoClave,
      'incluye': incluye,
    };
  }

  factory Servicio.fromMap(String id, Map<String, dynamic> data) {
    return Servicio(
      id: id,
      nombre: data['nombre'] as String? ?? 'Sin nombre',
      categoria: data['categoria'] as String? ?? categoriasServicio.first,
      descripcion: data['descripcion'] as String? ?? 'Sin descripción',
      duracion: data['duracion'] as String? ?? 'No especificada',
      precio: (data['precio'] as num?)?.toDouble() ?? 0,
      iconoClave: data['iconoClave'] as String? ?? iconoPorDefecto,
      incluye:
          (data['incluye'] as List?)?.map((e) => e.toString()).toList() ??
          const [],
    );
  }
}
