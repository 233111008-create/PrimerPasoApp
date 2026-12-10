import 'package:flutter/material.dart';

import 'core_theme.dart';

/// Abre una hoja que se sobrepone a la pantalla actual (el usuario sigue
/// viendo lo que tenía detrás). Se usa para agregar o editar contenido.
/// Devuelve lo que la hoja entregue en `Navigator.pop`.
Future<T?> mostrarHojaAdmin<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.fondo,
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: builder,
  );
}

/// Contenedor común de las hojas de administración: asa, título, botón de
/// cerrar y contenido con scroll que sube cuando aparece el teclado.
class HojaAdmin extends StatelessWidget {
  final String titulo;
  final Widget hijo;

  const HojaAdmin({super.key, required this.titulo, required this.hijo});

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: media.size.height * 0.92),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: AppSpacing.sm),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.borde,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.sm,
                0,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      titulo,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Cerrar',
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: hijo,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Diálogo de confirmación. Devuelve true solo si el usuario acepta.
Future<bool> confirmarAccion(
  BuildContext context, {
  required String titulo,
  required String mensaje,
  required String textoAccion,
  bool peligrosa = false,
}) async {
  final respuesta = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(titulo),
      content: Text(mensaje),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Cancelar'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(
            textoAccion,
            style: peligrosa ? const TextStyle(color: AppColors.favorito) : null,
          ),
        ),
      ],
    ),
  );
  return respuesta == true;
}

/// Pregunta antes de borrar algo.
Future<bool> confirmarEliminar(
  BuildContext context, {
  required String titulo,
  required String nombre,
}) {
  return confirmarAccion(
    context,
    titulo: titulo,
    mensaje:
        '¿Seguro que quieres eliminar "$nombre"?\n'
        'Esta acción no se puede deshacer.',
    textoAccion: 'Eliminar',
    peligrosa: true,
  );
}

/// Par de botones editar / eliminar que ve solo el administrador.
class AccionesAdmin extends StatelessWidget {
  final VoidCallback onEditar;
  final VoidCallback onEliminar;

  const AccionesAdmin({
    super.key,
    required this.onEditar,
    required this.onEliminar,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Editar',
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.edit_outlined, color: AppColors.primario),
          onPressed: onEditar,
        ),
        IconButton(
          tooltip: 'Eliminar',
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.delete_outline, color: AppColors.favorito),
          onPressed: onEliminar,
        ),
      ],
    );
  }
}
