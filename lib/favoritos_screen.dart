import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core_theme.dart';
import 'favoritos_provider.dart';
import 'vacante_card.dart';
import 'vacante_detail_screen.dart';
import 'vacante_model.dart';
import 'vacante_repository.dart';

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
    if (lista.isEmpty) {
      return const Center(child: Text('Aún no has guardado oportunidades.'));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: lista.length,
      itemBuilder: (context, i) {
        final v = lista[i];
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
