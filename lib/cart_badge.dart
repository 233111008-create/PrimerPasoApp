import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'cart_provider.dart';
import 'cart_screen.dart';
import 'core_theme.dart';

/// Ícono del carrito con el número de servicios encima.
/// Una sola pieza reutilizable: va en Inicio, la tienda y el detalle.
class CartBadge extends StatelessWidget {
  const CartBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final cantidad = context.watch<CartProvider>().cantidad;

    return IconButton(
      tooltip: 'Carrito',
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const CartScreen()),
        );
      },
      icon: Stack(
        // Permite que el círculo rojo se dibuje un poco fuera del ícono.
        clipBehavior: Clip.none,
        children: [
          const Icon(Icons.shopping_cart_outlined),
          if (cantidad > 0)
            Positioned(
              right: -6,
              top: -6,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: AppColors.favorito,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  cantidad > 99 ? '99+' : '$cantidad',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
