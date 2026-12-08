import 'package:flutter/material.dart';

import 'core_theme.dart';
import 'vacante_image.dart';
import 'vacante_model.dart';

class VacanteCard extends StatelessWidget {
  final Vacante vacante;
  final bool esFavorito;
  final VoidCallback onTap;
  final VoidCallback onFavorito;

  const VacanteCard({
    super.key,
    required this.vacante,
    required this.esFavorito,
    required this.onTap,
    required this.onFavorito,
  });

  /// Aviso de plazo: "Vencida" o "Vence en N días" (solo si faltan 7 o menos).
  String? _textoPlazo() {
    final dias = vacante.diasRestantes;
    if (dias == null) return null;
    if (dias < 0) return 'Vencida';
    if (dias == 0) return 'Vence hoy';
    if (dias == 1) return 'Vence mañana';
    if (dias <= 7) return 'Vence en $dias días';
    return null;
  }

  Color _colorPlazo() {
    final dias = vacante.diasRestantes ?? 0;
    return dias < 0 ? AppColors.textoSecundario : AppColors.favorito;
  }

  @override
  Widget build(BuildContext context) {
    final color = AppColors.colorTipo(vacante.tipo);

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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: VacanteImage(
                  ruta: vacante.rutaImagen,
                  tipo: vacante.tipo,
                  width: 56,
                  height: 56,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vacante.titulo,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      vacante.empresa,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      children: [
                        _Etiqueta(texto: vacante.tipo, color: color),
                        _Etiqueta(
                          texto: vacante.modalidad,
                          color: AppColors.textoSecundario,
                        ),
                        if (_textoPlazo() != null)
                          _Etiqueta(
                            texto: _textoPlazo()!,
                            color: _colorPlazo(),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 16,
                          color: AppColors.textoSecundario,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            vacante.ubicacion,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onFavorito,
                icon: Icon(
                  esFavorito ? Icons.favorite : Icons.favorite_border,
                  color: esFavorito
                      ? AppColors.favorito
                      : AppColors.textoSecundario,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Etiqueta extends StatelessWidget {
  final String texto;
  final Color color;

  const _Etiqueta({required this.texto, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        texto,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
