import 'package:flutter/material.dart';

import 'core_theme.dart';

/// Íconos que el administrador puede elegir para un servicio o un consejo.
/// En Firestore solo se guarda la clave (ej. "documento"), no el ícono.
const Map<String, IconData> catalogoIconos = {
  'documento': Icons.description_outlined,
  'diseno': Icons.design_services_outlined,
  'carta': Icons.edit_note,
  'perfil': Icons.person_search_outlined,
  'entrevista': Icons.record_voice_over_outlined,
  'idioma': Icons.translate,
  'tabla': Icons.table_chart_outlined,
  'soporte': Icons.support_agent,
  'grupo': Icons.groups_outlined,
  'busqueda': Icons.search,
  'escuela': Icons.school_outlined,
  'correo': Icons.mark_email_read_outlined,
  'trabajo': Icons.work_outline,
  'idea': Icons.tips_and_updates_outlined,
  'tienda': Icons.storefront_outlined,
  'estrella': Icons.star_outline,
  'calendario': Icons.event_outlined,
  'curso': Icons.menu_book_outlined,
  'computadora': Icons.computer_outlined,
  'dinero': Icons.payments_outlined,
};

/// Clave que se usa cuando no se eligió ninguna.
const String iconoPorDefecto = 'estrella';

/// Devuelve el ícono de una clave (o una estrella si no existe).
IconData iconoDeClave(String? clave) =>
    catalogoIconos[clave] ?? catalogoIconos[iconoPorDefecto]!;

/// Cuadrícula para elegir un ícono dentro de un formulario.
class SelectorIcono extends StatelessWidget {
  final String valor;
  final ValueChanged<String> onCambio;

  const SelectorIcono({super.key, required this.valor, required this.onCambio});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final entrada in catalogoIconos.entries)
          Tooltip(
            message: entrada.key,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => onCambio(entrada.key),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: entrada.key == valor
                      ? AppColors.primario
                      : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: entrada.key == valor
                        ? AppColors.primario
                        : AppColors.borde,
                  ),
                ),
                child: Icon(
                  entrada.value,
                  size: 22,
                  color: entrada.key == valor
                      ? Colors.white
                      : AppColors.primario,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
