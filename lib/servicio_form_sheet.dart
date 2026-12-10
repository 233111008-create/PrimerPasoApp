import 'package:flutter/material.dart';

import 'admin_ui.dart';
import 'core_theme.dart';
import 'iconos_catalogo.dart';
import 'servicio_model.dart';
import 'servicio_repository.dart';

/// Hoja para crear o editar un servicio de la tienda (solo administrador).
/// Si recibe [servicio] edita; si no, crea uno nuevo.
/// Se abre con [ServicioFormSheet.mostrar] y devuelve true si hubo cambios.
class ServicioFormSheet extends StatefulWidget {
  final Servicio? servicio;

  const ServicioFormSheet({super.key, this.servicio});

  static Future<bool?> mostrar(BuildContext context, {Servicio? servicio}) {
    return mostrarHojaAdmin<bool>(
      context,
      builder: (_) => ServicioFormSheet(servicio: servicio),
    );
  }

  @override
  State<ServicioFormSheet> createState() => _ServicioFormSheetState();
}

class _ServicioFormSheetState extends State<ServicioFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final ServicioRepository _repository = ServicioRepository();

  late final TextEditingController _nombreCtrl;
  late final TextEditingController _descripcionCtrl;
  late final TextEditingController _duracionCtrl;
  late final TextEditingController _precioCtrl;
  late final TextEditingController _incluyeCtrl;
  late String _categoria;
  late String _icono;

  bool _guardando = false;
  String? _error;

  bool get _esEdicion => widget.servicio != null;

  @override
  void initState() {
    super.initState();
    final s = widget.servicio;
    _nombreCtrl = TextEditingController(text: s?.nombre);
    _descripcionCtrl = TextEditingController(text: s?.descripcion);
    _duracionCtrl = TextEditingController(text: s?.duracion);
    _precioCtrl = TextEditingController(
      text: s == null
          ? ''
          : (s.precio % 1 == 0
                ? s.precio.toStringAsFixed(0)
                : s.precio.toString()),
    );
    _incluyeCtrl = TextEditingController(text: s?.incluye.join('\n'));
    _categoria = s?.categoria ?? categoriasServicio.first;
    // Si el servicio trae una categoría que ya no existe, usa la primera.
    if (!categoriasServicio.contains(_categoria)) {
      _categoria = categoriasServicio.first;
    }
    _icono = catalogoIconos.containsKey(s?.iconoClave)
        ? s!.iconoClave
        : iconoPorDefecto;
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _descripcionCtrl.dispose();
    _duracionCtrl.dispose();
    _precioCtrl.dispose();
    _incluyeCtrl.dispose();
    super.dispose();
  }

  double? _leerPrecio() =>
      double.tryParse(_precioCtrl.text.trim().replaceAll(',', '.'));

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _guardando = true;
      _error = null;
    });

    final incluye = _incluyeCtrl.text
        .split('\n')
        .map((r) => r.trim())
        .where((r) => r.isNotEmpty)
        .toList();

    final servicio = Servicio(
      id: widget.servicio?.id ?? '',
      nombre: _nombreCtrl.text.trim(),
      categoria: _categoria,
      descripcion: _descripcionCtrl.text.trim(),
      duracion: _duracionCtrl.text.trim(),
      precio: _leerPrecio() ?? 0,
      iconoClave: _icono,
      incluye: incluye,
    );

    try {
      if (_esEdicion) {
        await _repository.actualizarServicio(servicio);
      } else {
        await _repository.crearServicio(servicio);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _esEdicion ? 'Servicio actualizado.' : 'Servicio agregado.',
          ),
        ),
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      debugPrint('Error al guardar el servicio: $e');
      if (!mounted) return;
      setState(
        () => _error =
            'Ocurrió un error al guardar el servicio. Revisa tu conexión '
            'e inténtalo de nuevo.',
      );
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  String? _requerido(String? valor, String mensaje) {
    if (valor == null || valor.trim().isEmpty) return mensaje;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return HojaAdmin(
      titulo: _esEdicion ? 'Editar servicio' : 'Nuevo servicio',
      hijo: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _nombreCtrl,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(labelText: 'Nombre'),
                  validator: (v) {
                    final r = _requerido(v, 'Escribe el nombre');
                    if (r != null) return r;
                    if (v!.trim().length < 3) return 'Usa al menos 3 caracteres';
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<String>(
                  initialValue: _categoria,
                  decoration: const InputDecoration(labelText: 'Categoría'),
                  items: categoriasServicio
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (valor) =>
                      setState(() => _categoria = valor ?? _categoria),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _precioCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Precio (MXN)',
                    prefixIcon: Icon(Icons.attach_money),
                  ),
                  validator: (v) {
                    final r = _requerido(v, 'Escribe el precio');
                    if (r != null) return r;
                    final precio = _leerPrecio();
                    if (precio == null || precio <= 0) {
                      return 'Escribe un precio válido, mayor a 0';
                    }
                    if (precio > 100000) return 'El precio es demasiado alto';
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _duracionCtrl,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Duración o entrega',
                    helperText: 'Ej. Entrega en 48 horas',
                    prefixIcon: Icon(Icons.schedule),
                  ),
                  validator: (v) => _requerido(v, 'Indica la duración'),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _descripcionCtrl,
                  maxLines: 4,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Descripción',
                    alignLabelWithHint: true,
                  ),
                  validator: (v) {
                    final r = _requerido(v, 'Escribe una descripción');
                    if (r != null) return r;
                    if (v!.trim().length < 20) {
                      return 'Describe el servicio con al menos 20 caracteres';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _incluyeCtrl,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Qué incluye',
                    helperText: 'Escribe un punto por línea',
                    alignLabelWithHint: true,
                  ),
                  validator: (v) {
                    final hay = (v ?? '')
                        .split('\n')
                        .any((r) => r.trim().isNotEmpty);
                    return hay ? null : 'Agrega al menos un punto';
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Ícono',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.sm),
                SelectorIcono(
                  valor: _icono,
                  onCambio: (clave) => setState(() => _icono = clave),
                ),
                if (_error != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    _error!,
                    style: const TextStyle(color: AppColors.favorito),
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _guardando ? null : _guardar,
                    child: _guardando
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            _esEdicion ? 'Guardar cambios' : 'Agregar servicio',
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
