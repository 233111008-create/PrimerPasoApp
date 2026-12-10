import 'package:flutter/material.dart';

import 'admin_ui.dart';
import 'auth_repository.dart';
import 'consejo_form_sheet.dart';
import 'consejo_model.dart';
import 'consejo_repository.dart';
import 'core_theme.dart';
import 'servicios_screen.dart';

/// Consejos básicos para postularse a una vacante, beca o práctica.
/// Los datos vienen de Firestore (colección `Consejo`); el administrador
/// puede agregar, editar y eliminar secciones desde aquí.
class ConsejosScreen extends StatefulWidget {
  const ConsejosScreen({super.key});

  @override
  State<ConsejosScreen> createState() => _ConsejosScreenState();
}

class _ConsejosScreenState extends State<ConsejosScreen> {
  final ConsejoRepository _repository = ConsejoRepository();
  final AuthRepository _auth = AuthRepository();
  List<Consejo> _consejos = [];
  bool _cargando = true;
  bool _esAdmin = false;
  String? _error;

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
      final lista = await _repository.obtenerConsejos();
      if (!mounted) return;
      setState(() => _consejos = lista);
    } catch (e) {
      debugPrint('Error al cargar los consejos: $e');
      if (!mounted) return;
      setState(
        () => _error = 'No se pudieron cargar los consejos. Revisa tu conexión.',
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

  /// Posición sugerida para un consejo nuevo: al final de la lista.
  int get _siguienteOrden => _consejos.isEmpty
      ? 1
      : _consejos.map((c) => c.orden).reduce((a, b) => a > b ? a : b) + 1;

  Future<void> _nuevo() async {
    final cambio = await ConsejoFormSheet.mostrar(
      context,
      ordenSugerido: _siguienteOrden,
    );
    if (cambio == true && mounted) _cargar();
  }

  Future<void> _editar(Consejo consejo) async {
    final cambio = await ConsejoFormSheet.mostrar(context, consejo: consejo);
    if (cambio == true && mounted) _cargar();
  }

  Future<void> _eliminar(Consejo consejo) async {
    final ok = await confirmarEliminar(
      context,
      titulo: 'Eliminar consejo',
      nombre: consejo.titulo,
    );
    if (!ok || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await _repository.eliminarConsejo(consejo.id);
      messenger.showSnackBar(const SnackBar(content: Text('Consejo eliminado.')));
      if (mounted) _cargar();
    } catch (e) {
      debugPrint('Error al eliminar el consejo: $e');
      messenger.showSnackBar(
        const SnackBar(content: Text('No se pudo eliminar el consejo.')),
      );
    }
  }

  Future<void> _cargarEjemplos() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await _repository.cargarEjemplos();
      messenger.showSnackBar(
        const SnackBar(content: Text('Consejos de ejemplo cargados.')),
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
  List<Widget> _contenido() {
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
    if (_consejos.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              const Text(
                'Todavía no hay consejos publicados.',
                textAlign: TextAlign.center,
              ),
              if (_esAdmin) ...[
                const SizedBox(height: AppSpacing.md),
                ElevatedButton(
                  onPressed: _cargarEjemplos,
                  child: const Text('Cargar consejos de ejemplo'),
                ),
              ],
            ],
          ),
        ),
      ];
    }
    return [
      for (final c in _consejos)
        _TarjetaConsejos(
          consejo: c,
          esAdmin: _esAdmin,
          onEditar: () => _editar(c),
          onEliminar: () => _eliminar(c),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Consejos'),
        actions: [
          if (_esAdmin)
            IconButton(
              tooltip: 'Agregar consejo',
              icon: const Icon(Icons.add),
              onPressed: _nuevo,
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _cargar,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Text(
              'Consejos para postularte',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Lo básico para llegar preparado a tu primera vacante, beca o práctica.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.lg),
            ..._contenido(),
            const SizedBox(height: AppSpacing.sm),
            const _InvitacionTienda(),
          ],
        ),
      ),
    );
  }
}

class _TarjetaConsejos extends StatelessWidget {
  final Consejo consejo;
  final bool esAdmin;
  final VoidCallback onEditar;
  final VoidCallback onEliminar;

  const _TarjetaConsejos({
    required this.consejo,
    required this.esAdmin,
    required this.onEditar,
    required this.onEliminar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: AppColors.sombra,
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primario.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(consejo.icono, color: AppColors.primario),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  consejo.titulo,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              if (esAdmin)
                AccionesAdmin(onEditar: onEditar, onEliminar: onEliminar),
            ],
          ),
          const SizedBox(height: 12),
          for (final punto in consejo.puntos)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.check_circle_outline,
                      size: 18,
                      color: AppColors.beca,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      punto,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.35,
                        color: AppColors.textoPrincipal,
                      ),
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

class _InvitacionTienda extends StatelessWidget {
  const _InvitacionTienda();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primario,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '¿Quieres ayuda personalizada?',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          const Text(
            'Revisa tu CV con un asesor o practica una entrevista antes de la real.',
            style: TextStyle(color: Colors.white70, height: 1.4),
          ),
          const SizedBox(height: AppSpacing.md),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.primario,
            ),
            onPressed: () {
              Navigator.push(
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
    );
  }
}
