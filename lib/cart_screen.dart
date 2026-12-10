import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'cart_item.dart';
import 'cart_provider.dart';
import 'core_theme.dart';
import 'servicio_detail_screen.dart';
import 'servicio_icono.dart';
import 'servicios_screen.dart';

/// Pantalla del carrito: lista de servicios con cantidad, subtotal y total.
/// watch en la pantalla (se redibuja al cambiar) y read en los botones.
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  Future<void> _confirmarVaciar(BuildContext context) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Vaciar carrito'),
        content: const Text('¿Quieres quitar todos los servicios del carrito?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Vaciar',
              style: TextStyle(color: AppColors.favorito),
            ),
          ),
        ],
      ),
    );
    if (confirmar == true && context.mounted) {
      context.read<CartProvider>().vaciar();
    }
  }

  @override
  Widget build(BuildContext context) {
    final carrito = context.watch<CartProvider>();
    final items = carrito.items;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi carrito'),
        actions: [
          if (!carrito.estaVacio)
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined),
              tooltip: 'Vaciar carrito',
              onPressed: () => _confirmarVaciar(context),
            ),
        ],
      ),
      body: carrito.estaVacio
          ? const _CarritoVacio()
          : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    itemCount: items.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) =>
                        _FilaCarrito(item: items[index]),
                  ),
                ),
                _ResumenTotal(total: carrito.total, cantidad: carrito.cantidad),
              ],
            ),
    );
  }
}

class _CarritoVacio extends StatelessWidget {
  const _CarritoVacio();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.primario.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.shopping_cart_outlined,
                size: 56,
                color: AppColors.primario,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Tu carrito está vacío',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Agrega servicios para mejorar tu CV o practicar tu entrevista.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.lg),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pushReplacement(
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
      ),
    );
  }
}

/// Una fila por servicio: ícono, nombre, precio, subtotal y botones −, + y quitar.
class _FilaCarrito extends StatelessWidget {
  final CartItem item;

  const _FilaCarrito({required this.item});

  @override
  Widget build(BuildContext context) {
    final carrito = context.read<CartProvider>();
    final servicio = item.servicio;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: AppColors.sombra,
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      ServicioDetailScreen(servicio: servicio),
                ),
              );
            },
            child: ServicioIcono(servicio: servicio),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.xs),
                        child: Text(
                          servicio.nombre,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textoPrincipal,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: AppColors.favorito,
                      ),
                      tooltip: 'Quitar',
                      onPressed: () => carrito.eliminar(servicio.id),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${servicio.precioTexto} c/u',
                            style: const TextStyle(
                              color: AppColors.textoSecundario,
                            ),
                          ),
                          Text(
                            'Subtotal: \$${item.subtotal.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: AppColors.beca,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline),
                          tooltip: 'Quitar uno',
                          onPressed: () => carrito.quitarUno(servicio.id),
                        ),
                        Text(
                          '${item.cantidad}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline),
                          tooltip: 'Agregar uno',
                          onPressed: () => carrito.agregar(servicio),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Barra inferior con el total.
class _ResumenTotal extends StatelessWidget {
  final double total;
  final int cantidad;

  const _ResumenTotal({required this.total, required this.cantidad});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textoPrincipal,
                  ),
                ),
                Text(
                  cantidad == 1 ? '1 servicio' : '$cantidad servicios',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
            Text(
              '\$${total.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.beca,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
