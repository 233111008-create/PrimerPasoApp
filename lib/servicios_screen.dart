import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'admin_ui.dart';
import 'auth_repository.dart';
import 'cart_badge.dart';
import 'cart_provider.dart';
import 'core_theme.dart';
import 'servicio_detail_screen.dart';
import 'servicio_form_sheet.dart';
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
  final AuthRepository _auth = AuthRepository();
  List<Servicio> _servicios = [];
  bool _cargando = true;
  bool _esAdmin = false;
  String? _error;
  String? _categoria;

  @override
  void initState() {
    super.initState();
    _cargar();
    _verificarAdmin();
  }

  Future<void> _cargar() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final lista = await _repository.obtenerServicios();
      if (!mounted) return;
      setState(() => _servicios = lista);
    } catch (e) {
      debugPrint('Error al cargar los servicios: $e');
      if (!mounted) return;
      setState(
        () => _error = 'No se pudieron cargar los servicios. Revisa tu conexión.',
      );
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  Future<void> _verificarAdmin() async {
    try {
      final admin = await _auth.esAdmin();
      if (!mounted) return;
      setState(() => _esAdmin = admin);
    } catch (e) {
      debugPrint('No se pudo verificar el rol: $e');
    }
  }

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

  Future<void> _nuevo() async {
    final cambio = await ServicioFormSheet.mostrar(context);
    if (cambio == true && mounted) _cargar();
  }

  Future<void> _editar(Servicio servicio) async {
    final cambio = await ServicioFormSheet.mostrar(
      context,
      servicio: servicio,
    );
    if (cambio == true && mounted) _cargar();
  }

  Future<void> _eliminar(Servicio servicio) async {
    final ok = await confirmarEliminar(
      context,
      titulo: 'Eliminar servicio',
      nombre: servicio.nombre,
    );
    if (!ok || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final carrito = context.read<CartProvider>();
    try {
      await _repository.eliminarServicio(servicio.id);
      // Si alguien lo tenía en el carrito, se quita para no cobrar algo que ya no existe.
      carrito.eliminar(servicio.id);
      messenger.showSnackBar(const SnackBar(content: Text('Servicio eliminado.')));
      if (mounted) _cargar();
    } catch (e) {
      debugPrint('Error al eliminar el servicio: $e');
      messenger.showSnackBar(
        const SnackBar(content: Text('No se pudo eliminar el servicio.')),
      );
    }
  }

  Future<void> _cargarEjemplos() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await _repository.cargarEjemplos();
      messenger.showSnackBar(
        const SnackBar(content: Text('Servicios de ejemplo cargados.')),
      );
      if (mounted) _cargar();
    } catch (e) {
      debugPrint('Error al cargar ejemplos: $e');
      messenger.showSnackBar(
        const SnackBar(content: Text('No se pudieron cargar los ejemplos.')),
      );
    }
  }

  /// Parte variable de la pantalla: cargando, error, vacío o la lista.
  List<Widget> _contenido(CartProvider carrito) {
    if (_cargando) {
      return const [
        Padding(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    if (_error != null) {
      return [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: AppSpacing.md),
              ElevatedButton(onPressed: _cargar, child: const Text('Reintentar')),
            ],
          ),
        ),
      ];
    }
    if (_servicios.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              const Text(
                'Todavía no hay servicios publicados.',
                textAlign: TextAlign.center,
              ),
              if (_esAdmin) ...[
                const SizedBox(height: AppSpacing.md),
                ElevatedButton(
                  onPressed: _cargarEjemplos,
                  child: const Text('Cargar servicios de ejemplo'),
                ),
              ],
            ],
          ),
        ),
      ];
    }
    final lista = ServicioRepository.filtrar(_servicios, categoria: _categoria);
    if (lista.isEmpty) {
      return const [
        Padding(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: Text(
            'No hay servicios en esta categoría.',
            textAlign: TextAlign.center,
          ),
        ),
      ];
    }
    return [
      for (final s in lista)
        _ServicioCard(
          servicio: s,
          enCarrito: carrito.cantidadDe(s.id),
          esAdmin: _esAdmin,
          onTap: () => _abrirDetalle(s),
          onAgregar: () => _agregar(s),
          onEditar: () => _editar(s),
          onEliminar: () => _eliminar(s),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final carrito = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tienda'),
        actions: [
          if (_esAdmin)
            IconButton(
              tooltip: 'Agregar servicio',
              icon: const Icon(Icons.add),
              onPressed: _nuevo,
            ),
          const CartBadge(),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _cargar,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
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
            ..._contenido(carrito),
          ],
        ),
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
  final bool esAdmin;
  final VoidCallback onTap;
  final VoidCallback onAgregar;
  final VoidCallback onEditar;
  final VoidCallback onEliminar;

  const _ServicioCard({
    required this.servicio,
    required this.enCarrito,
    required this.esAdmin,
    required this.onTap,
    required this.onAgregar,
    required this.onEditar,
    required this.onEliminar,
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
                    if (esAdmin)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: AccionesAdmin(
                          onEditar: onEditar,
                          onEliminar: onEliminar,
                        ),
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
