import 'servicio_model.dart';

/// Un servicio dentro del carrito y cuántas unidades hay de él.
class CartItem {
  final Servicio servicio;
  int cantidad;

  CartItem({required this.servicio, this.cantidad = 1});

  /// Precio por cantidad.
  double get subtotal => servicio.precio * cantidad;
}
