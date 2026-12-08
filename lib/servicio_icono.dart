import 'package:flutter/material.dart';

import 'servicio_model.dart';

/// Cuadro de color con el ícono del servicio. Se reutiliza en la tienda,
/// el detalle y el carrito (como VacanteImage en las oportunidades).
class ServicioIcono extends StatelessWidget {
  final Servicio servicio;
  final double tamano;

  const ServicioIcono({super.key, required this.servicio, this.tamano = 56});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: tamano,
      height: tamano,
      decoration: BoxDecoration(
        color: servicio.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(tamano / 4),
      ),
      child: Icon(servicio.icono, color: servicio.color, size: tamano / 2),
    );
  }
}
