import 'package:flutter/material.dart';

import 'core_theme.dart';
import 'vacante_image.dart';
import 'vacante_model.dart';
import 'vacante_repository.dart';

/// Formulario para crear o editar una oportunidad (solo administrador).
/// Si recibe [vacante] edita; si no, crea una nueva.
class VacanteFormScreen extends StatefulWidget {
  final Vacante? vacante;

  const VacanteFormScreen({super.key, this.vacante});

  @override
  State<VacanteFormScreen> createState() => _VacanteFormScreenState();
}

class _VacanteFormScreenState extends State<VacanteFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final VacanteRepository _repository = VacanteRepository();

  late final TextEditingController _tituloCtrl;
  late final TextEditingController _empresaCtrl;
  late final TextEditingController _ubicacionCtrl;
  late final TextEditingController _apoyoCtrl;
  late final TextEditingController _fechaCtrl;
  late final TextEditingController _descripcionCtrl;
  late final TextEditingController _requisitosCtrl;
  late final TextEditingController _imagenCtrl;
  late String _tipo;
  late String _modalidad;
  String _vistaPrevia = '';

  bool _guardando = false;
  String? _error;

  bool get _esEdicion => widget.vacante != null;

  @override
  void initState() {
    super.initState();
    final v = widget.vacante;
    _tituloCtrl = TextEditingController(text: v?.titulo);
    _empresaCtrl = TextEditingController(text: v?.empresa);
    _ubicacionCtrl = TextEditingController(text: v?.ubicacion);
    _apoyoCtrl = TextEditingController(text: v?.apoyo);
    _fechaCtrl = TextEditingController(text: v?.fechaLimite);
    _descripcionCtrl = TextEditingController(text: v?.descripcion);
    _requisitosCtrl = TextEditingController(text: v?.requisitos.join('\n'));
    _imagenCtrl = TextEditingController(text: v?.rutaImagen);
    _tipo = v?.tipo ?? tiposOportunidad.first;
    _modalidad = v?.modalidad ?? modalidades.first;
    _vistaPrevia = _imagenCtrl.text.trim();
  }

  @override
  void dispose() {
    _tituloCtrl.dispose();
    _empresaCtrl.dispose();
    _ubicacionCtrl.dispose();
    _apoyoCtrl.dispose();
    _fechaCtrl.dispose();
    _descripcionCtrl.dispose();
    _requisitosCtrl.dispose();
    _imagenCtrl.dispose();
    super.dispose();
  }

  String _formatoFecha(DateTime f) =>
      '${f.year.toString().padLeft(4, '0')}-'
      '${f.month.toString().padLeft(2, '0')}-'
      '${f.day.toString().padLeft(2, '0')}';

  Future<void> _elegirFecha() async {
    final actual = DateTime.tryParse(_fechaCtrl.text.trim());
    final elegida = await showDatePicker(
      context: context,
      initialDate: actual ?? DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      helpText: 'Fecha límite',
    );
    if (elegida != null) {
      setState(() => _fechaCtrl.text = _formatoFecha(elegida));
    }
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _guardando = true;
      _error = null;
    });

    final requisitos = _requisitosCtrl.text
        .split('\n')
        .map((r) => r.trim())
        .where((r) => r.isNotEmpty)
        .toList();
    final imagen = _imagenCtrl.text.trim();

    final vacante = Vacante(
      id: widget.vacante?.id ?? '',
      titulo: _tituloCtrl.text.trim(),
      empresa: _empresaCtrl.text.trim(),
      tipo: _tipo,
      modalidad: _modalidad,
      ubicacion: _ubicacionCtrl.text.trim(),
      apoyo: _apoyoCtrl.text.trim(),
      fechaLimite: _fechaCtrl.text.trim(),
      descripcion: _descripcionCtrl.text.trim(),
      requisitos: requisitos,
      rutaImagen: imagen.isEmpty ? null : imagen,
    );

    try {
      if (_esEdicion) {
        await _repository.actualizarVacante(vacante);
      } else {
        await _repository.crearVacante(vacante);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _esEdicion ? 'Oportunidad actualizada.' : 'Oportunidad publicada.',
          ),
        ),
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      debugPrint('Error al guardar la oportunidad: $e');
      if (!mounted) return;
      setState(
        () => _error =
            'Ocurrió un error al guardar la oportunidad. Revisa tu conexión '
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
    return Scaffold(
      appBar: AppBar(
        title: Text(_esEdicion ? 'Editar oportunidad' : 'Nueva oportunidad'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: SizedBox(
                      height: 150,
                      width: double.infinity,
                      child: VacanteImage(ruta: _vistaPrevia, tipo: _tipo),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _tituloCtrl,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(labelText: 'Título'),
                    validator: (v) {
                      final r = _requerido(v, 'Escribe el título');
                      if (r != null) return r;
                      if (v!.trim().length < 4) return 'Usa al menos 4 caracteres';
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _empresaCtrl,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Empresa u organización',
                    ),
                    validator: (v) => _requerido(v, 'Escribe la empresa'),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  DropdownButtonFormField<String>(
                    initialValue: _tipo,
                    decoration: const InputDecoration(labelText: 'Tipo'),
                    items: tiposOportunidad
                        .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                        .toList(),
                    onChanged: (valor) =>
                        setState(() => _tipo = valor ?? _tipo),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  DropdownButtonFormField<String>(
                    initialValue: _modalidad,
                    decoration: const InputDecoration(labelText: 'Modalidad'),
                    items: modalidades
                        .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                        .toList(),
                    onChanged: (valor) =>
                        setState(() => _modalidad = valor ?? _modalidad),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _ubicacionCtrl,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Ubicación',
                      prefixIcon: Icon(Icons.location_on_outlined),
                    ),
                    validator: (v) => _requerido(v, 'Escribe la ubicación'),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _apoyoCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Apoyo o sueldo',
                      prefixIcon: Icon(Icons.payments_outlined),
                    ),
                    validator: (v) => _requerido(v, 'Indica el apoyo o sueldo'),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _fechaCtrl,
                    readOnly: true,
                    onTap: _elegirFecha,
                    decoration: const InputDecoration(
                      labelText: 'Fecha límite (AAAA-MM-DD)',
                      prefixIcon: Icon(Icons.event_outlined),
                    ),
                    validator: (v) {
                      final texto = (v ?? '').trim();
                      if (texto.isEmpty) return 'Elige la fecha límite';
                      if (DateTime.tryParse(texto) == null) {
                        return 'Fecha no válida';
                      }
                      return null;
                    },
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
                        return 'Describe la oportunidad con al menos 20 caracteres';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _requisitosCtrl,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Requisitos',
                      helperText: 'Escribe un requisito por línea',
                      alignLabelWithHint: true,
                    ),
                    validator: (v) {
                      final hayRequisitos = (v ?? '')
                          .split('\n')
                          .any((r) => r.trim().isNotEmpty);
                      return hayRequisitos
                          ? null
                          : 'Agrega al menos un requisito';
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _imagenCtrl,
                    keyboardType: TextInputType.url,
                    decoration: InputDecoration(
                      labelText: 'Imagen (opcional: URL o ruta local)',
                      helperText: 'Pega la URL de una imagen y pulsa el ojo',
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.visibility),
                        tooltip: 'Vista previa',
                        onPressed: () => setState(
                          () => _vistaPrevia = _imagenCtrl.text.trim(),
                        ),
                      ),
                    ),
                    validator: (v) {
                      final texto = (v ?? '').trim();
                      if (texto.startsWith('http')) {
                        final uri = Uri.tryParse(texto);
                        if (uri == null || !uri.hasAuthority) {
                          return 'La URL de la imagen no es válida';
                        }
                      }
                      return null;
                    },
                    onFieldSubmitted: (valor) =>
                        setState(() => _vistaPrevia = valor.trim()),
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
                              _esEdicion
                                  ? 'Guardar cambios'
                                  : 'Publicar oportunidad',
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
