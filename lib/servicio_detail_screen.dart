import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'cart_badge.dart';
import 'cart_provider.dart';
import 'cart_screen.dart';
import 'core_theme.dart';
import 'servicio_model.dart';

/// Detalle de un servicio: recibe el [Servicio] como argumento de navegación.
class ServicioDetailScreen extends StatelessWidget {
  final Servicio servicio;

  const ServicioDetailScreen({super.key, required this.servicio});

  @override
  Widget build(BuildContext context) {
    final enCarrito = context.watch<CartProvider>().cantidadDe(servicio.id);
    final estilo = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(servicio.categoria),
        actions: const [CartBadge()],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Container(
            height: 160,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: servicio.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(servicio.icono, size: 72, color: servicio.color),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(servicio.nombre, style: estilo.headlineSmall),
          const SizedBox(height: AppSpacing.xs),
          Text(
            servicio.precioTexto,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.beca,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          _Dato(
            icono: Icons.schedule,
            titulo: 'Duración',
            valor: servicio.duracion,
          ),
          _Dato(
            icono: Icons.category_outlined,
            titulo: 'Categoría',
            valor: servicio.categoria,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text('Descripción', style: estilo.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Text(servicio.descripcion, style: estilo.bodyMedium),
          const SizedBox(height: AppSpacing.lg),
          Text('Incluye', style: estilo.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          for (final punto in servicio.incluye)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    size: 20,
                    color: AppColors.primario,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: Text(punto, style: estilo.bodyMedium)),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.lg),
          if (enCarrito > 0) ...[
            Container(
              padding: const EdgeInsets.only(left: AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.beca.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: AppColors.beca),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      enCarrito == 1
                          ? 'Ya está en tu carrito'
                          : 'Tienes $enCarrito en tu carrito',
                      style: const TextStyle(
                        color: AppColors.beca,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const CartScreen(),
                        ),
                      );
                    },
                    child: const Text('Ver carrito'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                context.read<CartProvider>().agregar(servicio);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${servicio.nombre} agregado al carrito'),
                    duration: const Duration(seconds: 1),
                  ),
                );
              },
              icon: const Icon(Icons.add_shopping_cart),
              label: Text(enCarrito > 0 ? 'Agregar otro' : 'Agregar al carrito'),
            ),
          ),
        ],
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String valor;

  const _Dato({required this.icono, required this.titulo, required this.valor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, color: AppColors.primario),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo, style: Theme.of(context).textTheme.bodyMedium),
                Text(
                  valor,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textoPrincipal,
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
