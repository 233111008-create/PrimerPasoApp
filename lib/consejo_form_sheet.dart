import 'package:flutter/material.dart';

import 'admin_ui.dart';
import 'consejo_model.dart';
import 'consejo_repository.dart';
import 'core_theme.dart';
import 'iconos_catalogo.dart';

/// Hoja para crear o editar una sección de consejos (solo administrador).
/// Si recibe [consejo] edita; si no, crea una nueva en la posición
/// [ordenSugerido]. Se abre con [ConsejoFormSheet.mostrar] y devuelve true
/// si hubo cambios.
class ConsejoFormSheet extends StatefulWidget {
  final Consejo? consejo;
  final int ordenSugerido;

  const ConsejoFormSheet({super.key, this.consejo, this.ordenSugerido = 1});

  static Future<bool?> mostrar(
    BuildContext context, {
    Consejo? consejo,
    int ordenSugerido = 1,
  }) {
    return mostrarHojaAdmin<bool>(
      context,
      builder: (_) =>
          ConsejoFormSheet(consejo: consejo, ordenSugerido: ordenSugerido),
    );
  }

  @override
  State<ConsejoFormSheet> createState() => _ConsejoFormSheetState();
}

class _ConsejoFormSheetState extends State<ConsejoFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final ConsejoRepository _repository = ConsejoRepository();

  late final TextEditingController _tituloCtrl;
  late final TextEditingController _puntosCtrl;
  late final TextEditingController _ordenCtrl;
  late String _icono;

  bool _guardando = false;
  String? _error;

  bool get _esEdicion => widget.consejo != null;

  @override
  void initState() {
    super.initState();
    final c = widget.consejo;
    _tituloCtrl = TextEditingController(text: c?.titulo);
    _puntosCtrl = TextEditingController(text: c?.puntos.join('\n'));
    _ordenCtrl = TextEditingController(
      text: '${c?.orden ?? widget.ordenSugerido}',
    );
    _icono = catalogoIconos.containsKey(c?.iconoClave)
        ? c!.iconoClave
        : iconoPorDefecto;
  }

  @override
  void dispose() {
    _tituloCtrl.dispose();
    _puntosCtrl.dispose();
    _ordenCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _guardando = true;
      _error = null;
    });

    final puntos = _puntosCtrl.text
        .split('\n')
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList();

    final consejo = Consejo(
      id: widget.consejo?.id ?? '',
      titulo: _tituloCtrl.text.trim(),
      iconoClave: _icono,
      puntos: puntos,
      orden: int.parse(_ordenCtrl.text.trim()),
    );

    try {
      if (_esEdicion) {
        await _repository.actualizarConsejo(consejo);
      } else {
        await _repository.crearConsejo(consejo);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _esEdicion ? 'Consejo actualizado.' : 'Consejo agregado.',
          ),
        ),
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      debugPrint('Error al guardar el consejo: $e');
      if (!mounted) return;
      setState(
        () => _error =
            'Ocurrió un error al guardar el consejo. Revisa tu conexión '
            'e inténtalo de nuevo.',
      );
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return HojaAdmin(
      titulo: _esEdicion ? 'Editar consejo' : 'Nuevo consejo',
      hijo: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _tituloCtrl,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Título de la sección',
                  ),
                  validator: (v) {
                    final texto = (v ?? '').trim();
                    if (texto.isEmpty) return 'Escribe el título';
                    if (texto.length < 3) return 'Usa al menos 3 caracteres';
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _puntosCtrl,
                  maxLines: 6,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Consejos',
                    helperText: 'Escribe un consejo por línea',
                    alignLabelWithHint: true,
                  ),
                  validator: (v) {
                    final hay = (v ?? '')
                        .split('\n')
                        .any((p) => p.trim().isNotEmpty);
                    return hay ? null : 'Agrega al menos un consejo';
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _ordenCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Posición',
                    helperText: '1 aparece primero',
                    prefixIcon: Icon(Icons.format_list_numbered),
                  ),
                  validator: (v) {
                    final n = int.tryParse((v ?? '').trim());
                    if (n == null) return 'Escribe un número entero';
                    if (n < 1 || n > 999) return 'Usa un número entre 1 y 999';
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                Text('Ícono', style: Theme.of(context).textTheme.bodyMedium),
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
                            _esEdicion ? 'Guardar cambios' : 'Agregar consejo',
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
