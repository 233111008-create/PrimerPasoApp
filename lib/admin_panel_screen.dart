import 'package:flutter/material.dart';

import 'admin_ui.dart';
import 'consejo_form_sheet.dart';
import 'consejo_model.dart';
import 'consejo_repository.dart';
import 'core_theme.dart';
import 'servicio_form_sheet.dart';
import 'servicio_model.dart';
import 'servicio_repository.dart';
import 'vacante_form_screen.dart';
import 'vacante_model.dart';
import 'vacante_repository.dart';

/// Panel global del administrador: desde aquí se agregan, editan y eliminan
/// las oportunidades (vacantes, becas, prácticas), los servicios de la
/// tienda y los consejos. Los formularios se abren sobre esta pantalla.
class AdminPanelScreen extends StatelessWidget {
  const AdminPanelScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Panel de administración'),
          bottom: const TabBar(
            labelColor: AppColors.primario,
            unselectedLabelColor: AppColors.textoSecundario,
            indicatorColor: AppColors.primario,
            tabs: [
              Tab(text: 'Oportunidades'),
              Tab(text: 'Tienda'),
              Tab(text: 'Consejos'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _PestanaAdmin<Vacante>(
              nombre: 'oportunidad',
              cargar: () => VacanteRepository().obtenerVacantes(),
              titulo: (v) => v.titulo,
              subtitulo: (v) => '${v.tipo} · ${v.empresa} · ${v.fechaLimite}',
              icono: (v) => AppColors.iconoTipo(v.tipo),
              color: (v) => AppColors.colorTipo(v.tipo),
              onNuevo: () => VacanteFormScreen.mostrar(context),
              onEditar: (v) => VacanteFormScreen.mostrar(context, vacante: v),
              onEliminar: (v) => VacanteRepository().eliminarVacante(v.id),
              onEjemplos: () => VacanteRepository().cargarEjemplos(),
            ),
            _PestanaAdmin<Servicio>(
              nombre: 'servicio',
              cargar: () => ServicioRepository().obtenerServicios(),
              titulo: (s) => s.nombre,
              subtitulo: (s) => '${s.categoria} · ${s.precioTexto}',
              icono: (s) => s.icono,
              color: (s) => s.color,
              onNuevo: () => ServicioFormSheet.mostrar(context),
              onEditar: (s) => ServicioFormSheet.mostrar(context, servicio: s),
              onEliminar: (s) => ServicioRepository().eliminarServicio(s.id),
              onEjemplos: () => ServicioRepository().cargarEjemplos(),
            ),
            _PestanaAdmin<Consejo>(
              nombre: 'consejo',
              cargar: () => ConsejoRepository().obtenerConsejos(),
              titulo: (c) => c.titulo,
              subtitulo: (c) => '${c.puntos.length} consejos · posición ${c.orden}',
              icono: (c) => c.icono,
              color: (c) => AppColors.primario,
              // La posición nueva va al final; el formulario deja cambiarla.
              onNuevo: () async {
                var siguiente = 1;
                try {
                  final lista = await ConsejoRepository().obtenerConsejos();
                  if (lista.isNotEmpty) {
                    siguiente =
                        lista.map((c) => c.orden).reduce((a, b) => a > b ? a : b) +
                        1;
                  }
                } catch (e) {
                  debugPrint('No se pudo calcular la posición: $e');
                }
                if (!context.mounted) return null;
                return ConsejoFormSheet.mostrar(
                  context,
                  ordenSugerido: siguiente,
                );
              },
              onEditar: (c) => ConsejoFormSheet.mostrar(context, consejo: c),
              onEliminar: (c) => ConsejoRepository().eliminarConsejo(c.id),
              onEjemplos: () => ConsejoRepository().cargarEjemplos(),
            ),
          ],
        ),
      ),
    );
  }
}

/// Una pestaña del panel: lista de elementos con botones para agregar,
/// editar, eliminar y cargar ejemplos. Es genérica para reutilizarla en las
/// tres secciones.
class _PestanaAdmin<T> extends StatefulWidget {
  /// Nombre en singular, en minúsculas (ej. "servicio").
  final String nombre;
  final Future<List<T>> Function() cargar;
  final String Function(T) titulo;
  final String Function(T) subtitulo;
  final IconData Function(T) icono;
  final Color Function(T) color;
  final Future<bool?> Function() onNuevo;
  final Future<bool?> Function(T) onEditar;
  final Future<void> Function(T) onEliminar;
  final Future<void> Function() onEjemplos;

  const _PestanaAdmin({
    required this.nombre,
    required this.cargar,
    required this.titulo,
    required this.subtitulo,
    required this.icono,
    required this.color,
    required this.onNuevo,
    required this.onEditar,
    required this.onEliminar,
    required this.onEjemplos,
  });

  @override
  State<_PestanaAdmin<T>> createState() => _PestanaAdminState<T>();
}

class _PestanaAdminState<T> extends State<_PestanaAdmin<T>>
    with AutomaticKeepAliveClientMixin {
  List<T> _elementos = [];
  bool _cargando = true;
  String? _error;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final lista = await widget.cargar();
      if (!mounted) return;
      setState(() => _elementos = lista);
    } catch (e) {
      debugPrint('Error al cargar (${widget.nombre}): $e');
      if (!mounted) return;
      setState(() => _error = 'No se pudo cargar la lista. Revisa tu conexión.');
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  Future<void> _nuevo() async {
    final cambio = await widget.onNuevo();
    if (cambio == true && mounted) _cargar();
  }

  Future<void> _editar(T elemento) async {
    final cambio = await widget.onEditar(elemento);
    if (cambio == true && mounted) _cargar();
  }

  Future<void> _eliminar(T elemento) async {
    final ok = await confirmarEliminar(
      context,
      titulo: 'Eliminar ${widget.nombre}',
      nombre: widget.titulo(elemento),
    );
    if (!ok || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await widget.onEliminar(elemento);
      messenger.showSnackBar(
        const SnackBar(content: Text('Elemento eliminado.')),
      );
      if (mounted) _cargar();
    } catch (e) {
      debugPrint('Error al eliminar (${widget.nombre}): $e');
      messenger.showSnackBar(
        const SnackBar(content: Text('No se pudo eliminar.')),
      );
    }
  }

  Future<void> _ejemplos() async {
    final ok = await confirmarAccion(
      context,
      titulo: 'Cargar ejemplos',
      mensaje:
          'Se agregarán los ejemplos de la app. Si ya los cargaste antes, '
          'se vuelven a escribir con su contenido original.',
      textoAccion: 'Cargar',
    );
    if (!ok || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await widget.onEjemplos();
      messenger.showSnackBar(
        const SnackBar(content: Text('Ejemplos cargados.')),
      );
      if (mounted) _cargar();
    } catch (e) {
      debugPrint('Error al cargar ejemplos (${widget.nombre}): $e');
      messenger.showSnackBar(
        const SnackBar(content: Text('No se pudieron cargar los ejemplos.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // requerido por AutomaticKeepAliveClientMixin
    return RefreshIndicator(
      onRefresh: _cargar,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _nuevo,
                  icon: const Icon(Icons.add),
                  label: Text('Agregar ${widget.nombre}'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              IconButton(
                tooltip: 'Cargar ejemplos',
                onPressed: _ejemplos,
                icon: const Icon(
                  Icons.library_add_outlined,
                  color: AppColors.primario,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (_cargando)
            const Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_error != null)
            Column(
              children: [
                Text(_error!, textAlign: TextAlign.center),
                const SizedBox(height: AppSpacing.md),
                ElevatedButton(
                  onPressed: _cargar,
                  child: const Text('Reintentar'),
                ),
              ],
            )
          else if (_elementos.isEmpty)
            const Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: Text(
                'Todavía no hay nada aquí. Agrega uno o carga los ejemplos.',
                textAlign: TextAlign.center,
              ),
            )
          else ...[
            Text(
              _elementos.length == 1
                  ? '1 elemento'
                  : '${_elementos.length} elementos',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            for (final e in _elementos)
              Card(
                elevation: 1,
                shadowColor: AppColors.sombra,
                margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: widget.color(e).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(widget.icono(e), color: widget.color(e)),
                  ),
                  title: Text(
                    widget.titulo(e),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    widget.subtitulo(e),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: AccionesAdmin(
                    onEditar: () => _editar(e),
                    onEliminar: () => _eliminar(e),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
