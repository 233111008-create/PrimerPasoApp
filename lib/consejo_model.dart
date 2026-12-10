import 'package:flutter/material.dart';

import 'iconos_catalogo.dart';

/// Sección de consejos para postularse (título, ícono y varios puntos).
/// Se guarda en la colección `Consejo` de Firestore; [orden] define en qué
/// posición aparece en la pantalla (1 = primero).
class Consejo {
  final String id;
  final String titulo;
  final String iconoClave; // clave de catalogoIconos
  final List<String> puntos;
  final int orden;

  const Consejo({
    required this.id,
    required this.titulo,
    required this.iconoClave,
    required this.puntos,
    required this.orden,
  });

  IconData get icono => iconoDeClave(iconoClave);

  Map<String, dynamic> toMap() {
    return {
      'titulo': titulo,
      'iconoClave': iconoClave,
      'puntos': puntos,
      'orden': orden,
    };
  }

  factory Consejo.fromMap(String id, Map<String, dynamic> data) {
    return Consejo(
      id: id,
      titulo: data['titulo'] as String? ?? 'Sin título',
      iconoClave: data['iconoClave'] as String? ?? iconoPorDefecto,
      puntos:
          (data['puntos'] as List?)?.map((e) => e.toString()).toList() ??
          const [],
      orden: (data['orden'] as num?)?.toInt() ?? 0,
    );
  }
}
