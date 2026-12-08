import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core_theme.dart';
import 'custom_button.dart';
import 'favoritos_provider.dart';
import 'vacante_form_screen.dart';
import 'vacante_image.dart';
import 'vacante_model.dart';
import 'vacante_repository.dart';

/// Detalle: recibe la [Vacante] como argumento de navegación.
/// Si [esAdmin] es true, muestra los botones de editar y eliminar.
/// Al terminar devuelve true si hubo cambios para que la lista se recargue.
class VacanteDetailScreen extends StatelessWidget {
  final Vacante vacante;
  final bool esAdmin;

  const VacanteDetailScreen({
    super.key,
    required this.vacante,
    this.esAdmin = false,
  });

  Future<void> _editar(BuildContext context) async {
    final cambio = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => VacanteFormScreen(vacante: vacante),
      ),
    );
    if (cambio == true && context.mounted) Navigator.pop(context, true);
  }

  Future<void> _eliminar(BuildContext context) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar oportunidad'),
        content: Text(
          '¿Seguro que quieres eliminar "${vacante.titulo}"?\n'
          'Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Eliminar',
              style: TextStyle(color: AppColors.favorito),
            ),
          ),
        ],
      ),
    );
    if (confirmar != true) return;
    try {
      await VacanteRepository().eliminarVacante(vacante.id);
      if (!context.mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      debugPrint('Error al eliminar la oportunidad: $e');
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo eliminar la oportunidad.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final esFavorito = context.watch<FavoritosProvider>().esFavorito(
      vacante.id,
    );
    final estilo = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(vacante.tipo),
        actions: [
          if (esAdmin) ...[
            IconButton(
              tooltip: 'Editar',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => _editar(context),
            ),
            IconButton(
              tooltip: 'Eliminar',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _eliminar(context),
            ),
          ],
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              height: 180,
              width: double.infinity,
              child: VacanteImage(ruta: vacante.rutaImagen, tipo: vacante.tipo),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(vacante.titulo, style: estilo.headlineSmall),
          const SizedBox(height: AppSpacing.xs),
          Text(vacante.empresa, style: estilo.bodyMedium),
          const SizedBox(height: AppSpacing.lg),
          _Dato(
            icono: Icons.location_on_outlined,
            titulo: 'Ubicación',
            valor: '${vacante.ubicacion} · ${vacante.modalidad}',
          ),
          _Dato(
            icono: Icons.payments_outlined,
            titulo: 'Apoyo',
            valor: vacante.apoyo,
          ),
          _Dato(
            icono: Icons.event_outlined,
            titulo: 'Fecha límite',
            valor: vacante.fechaLimite,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text('Descripción', style: estilo.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Text(vacante.descripcion, style: estilo.bodyMedium),
          const SizedBox(height: AppSpacing.lg),
          Text('Requisitos', style: estilo.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          for (final r in vacante.requisitos)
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
                  Expanded(child: Text(r, style: estilo.bodyMedium)),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.lg),
          CustomButton(
            texto: esFavorito ? 'Quitar de favoritos' : 'Guardar en favoritos',
            icono: esFavorito ? Icons.favorite : Icons.favorite_border,
            onPressed: () => alternarFavorito(context, vacante.id),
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
