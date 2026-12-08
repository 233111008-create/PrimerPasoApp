import 'package:flutter/material.dart';

import 'core_theme.dart';

/// Muestra la imagen de una oportunidad: URL (http/https) o ruta de asset.
/// Si no hay imagen o falla la carga, muestra un ícono según el tipo.
class VacanteImage extends StatelessWidget {
  final String? ruta;
  final String tipo;
  final double? width;
  final double? height;
  final BoxFit fit;

  const VacanteImage({
    super.key,
    required this.ruta,
    required this.tipo,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  bool get _esUrl =>
      ruta != null && (ruta!.startsWith('http://') || ruta!.startsWith('https://'));

  Widget _placeholder() {
    final color = AppColors.colorTipo(tipo);
    return Container(
      width: width,
      height: height,
      color: color.withValues(alpha: 0.12),
      alignment: Alignment.center,
      child: Icon(AppColors.iconoTipo(tipo), size: 32, color: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = ruta?.trim() ?? '';
    if (r.isEmpty) return _placeholder();
    if (_esUrl) {
      return Image.network(
        r,
        width: width,
        height: height,
        fit: fit,
        loadingBuilder: (context, child, progreso) {
          if (progreso == null) return child;
          return SizedBox(
            width: width,
            height: height,
            child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
          );
        },
        errorBuilder: (context, error, stackTrace) => _placeholder(),
      );
    }
    return Image.asset(
      r,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) => _placeholder(),
    );
  }
}
