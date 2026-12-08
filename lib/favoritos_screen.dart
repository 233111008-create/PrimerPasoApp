import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core_theme.dart';
import 'favoritos_provider.dart';
import 'vacante_card.dart';
import 'vacante_detail_screen.dart';
import 'vacante_model.dart';
import 'vacante_repository.dart';
import 'vacantes_screen.dart';

class FavoritosScreen extends StatefulWidget {
  const FavoritosScreen({super.key});

  @override
  State<FavoritosScreen> createState() => _FavoritosScreenState();
}

class _FavoritosScreenState extends State<FavoritosScreen> {
  final VacanteRepository _repository = VacanteRepository();
  List<Vacante> _vacantes = [];
  bool _cargando = true;
  String? _error;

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
      final lista = await _repository.obtenerVacantes();
      if (!mounted) return;
      setState(() => _vacantes = lista);
    } catch (e) {
      debugPrint('Error al cargar favoritos: $e');
      if (!mounted) return;
      setState(() => _error = 'No se pudieron cargar tus favoritos.');
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  Widget _contenido(FavoritosProvider provider) {
    if (_cargando) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!),
            const SizedBox(height: AppSpacing.md),
            ElevatedButton(onPressed: _cargar, child: const Text('Reintentar')),
          ],
        ),
      );
    }
    // Solo se muestran los favoritos que todavía existen en Firestore.
    final lista = _vacantes.where((v) => provider.esFavorito(v.id)).toList();
    if (lista.isEmpty) return const _SinFavoritos();

    return RefreshIndicator(
      onRefresh: _cargar,
      child: ListView.builder(
        padding: const EdgeInsets.all(AppSpacing.md),
        // El primer elemento es el contador.
        itemCount: lista.length + 1,
        itemBuilder: (context, i) {
          if (i == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Text(
                lista.length == 1
                    ? '1 oportunidad guardada'
                    : '${lista.length} oportunidades guardadas',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            );
          }
          final v = lista[i - 1];
          return VacanteCard(
            vacante: v,
            esFavorito: true,
            onFavorito: () => alternarFavorito(context, v.id),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => VacanteDetailScreen(vacante: v),
                ),
              );
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FavoritosProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Mis favoritos')),
      body: _contenido(provider),
    );
  }
}

class _SinFavoritos extends StatelessWidget {
  const _SinFavoritos();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.favorito.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.favorite_border,
                size: 56,
                color: AppColors.favorito,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Aún no has guardado oportunidades',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Toca el corazón en cualquier vacante, beca o práctica para verla aquí.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.lg),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const VacantesScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.search),
              label: const Text('Explorar oportunidades'),
            ),
          ],
        ),
      ),
    );
  }
}
