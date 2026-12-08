import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'cart_badge.dart';
import 'cart_provider.dart';
import 'core_theme.dart';
import 'servicio_detail_screen.dart';
import 'servicio_icono.dart';
import 'servicio_model.dart';
import 'servicio_repository.dart';

/// Tienda: servicios para prepararse antes de postularse.
class ServiciosScreen extends StatefulWidget {
  const ServiciosScreen({super.key});

  @override
  State<ServiciosScreen> createState() => _ServiciosScreenState();
}

class _ServiciosScreenState extends State<ServiciosScreen> {
  final ServicioRepository _repository = ServicioRepository();
  String? _categoria;

  void _agregar(Servicio servicio) {
    context.read<CartProvider>().agregar(servicio);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${servicio.nombre} agregado al carrito'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _abrirDetalle(Servicio servicio) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ServicioDetailScreen(servicio: servicio),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final carrito = context.watch<CartProvider>();
    final lista = ServicioRepository.filtrar(
      _repository.obtenerServicios(),
      categoria: _categoria,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tienda'),
        actions: const [CartBadge()],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Text(
            'Prepárate para postularte',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Mejora tu CV, practica tu entrevista o toma un curso corto.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              _chip('Todos', null),
              for (final c in categoriasServicio) _chip(c, c),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          for (final s in lista)
            _ServicioCard(
              servicio: s,
              enCarrito: carrito.cantidadDe(s.id),
              onTap: () => _abrirDetalle(s),
              onAgregar: () => _agregar(s),
            ),
        ],
      ),
    );
  }

  Widget _chip(String texto, String? categoria) {
    final seleccionado = _categoria == categoria;
    return FilterChip(
      label: Text(texto),
      selected: seleccionado,
      showCheckmark: false,
      labelStyle: TextStyle(
        color: seleccionado ? Colors.white : AppColors.primario,
      ),
      onSelected: (_) => setState(() => _categoria = categoria),
    );
  }
}

class _ServicioCard extends StatelessWidget {
  final Servicio servicio;
  final int enCarrito;
  final VoidCallback onTap;
  final VoidCallback onAgregar;

  const _ServicioCard({
    required this.servicio,
    required this.enCarrito,
    required this.onTap,
    required this.onAgregar,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shadowColor: AppColors.sombra,
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              ServicioIcono(servicio: servicio),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      servicio.nombre,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        const Icon(
                          Icons.schedule,
                          size: 16,
                          color: AppColors.textoSecundario,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            servicio.duracion,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textoSecundario,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Text(
                          servicio.precioTexto,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primario,
                          ),
                        ),
                        if (enCarrito > 0) ...[
                          const SizedBox(width: AppSpacing.sm),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.beca.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '$enCarrito en carrito',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.beca,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Agregar al carrito',
                onPressed: onAgregar,
                icon: const Icon(
                  Icons.add_shopping_cart,
                  color: AppColors.primario,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
