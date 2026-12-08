import 'package:flutter/material.dart';

import 'cart_item.dart';
import 'servicio_model.dart';

/// Carrito de compras de la tienda de servicios.
/// Vive en memoria: se pierde al cerrar la app y se vacía al cerrar sesión.
class CartProvider extends ChangeNotifier {
  // La clave es el id del servicio.
  final Map<String, CartItem> _items = {};

  List<CartItem> get items => _items.values.toList();

  /// Total de unidades en el carrito (lo que muestra la insignia).
  int get cantidad =>
      _items.values.fold(0, (suma, item) => suma + item.cantidad);

  double get total =>
      _items.values.fold(0.0, (suma, item) => suma + item.subtotal);

  bool get estaVacio => _items.isEmpty;

  /// Cuántas unidades hay de un servicio (0 si no está en el carrito).
  int cantidadDe(String id) => _items[id]?.cantidad ?? 0;

  void agregar(Servicio servicio) {
    final existente = _items[servicio.id];
    if (existente != null) {
      existente.cantidad++;
    } else {
      _items[servicio.id] = CartItem(servicio: servicio);
    }
    notifyListeners();
  }

  void quitarUno(String id) {
    final item = _items[id];
    if (item == null) return;
    if (item.cantidad > 1) {
      item.cantidad--;
    } else {
      _items.remove(id);
    }
    notifyListeners();
  }

  void eliminar(String id) {
    _items.remove(id);
    notifyListeners();
  }

  void vaciar() {
    _items.clear();
    notifyListeners();
  }
}
