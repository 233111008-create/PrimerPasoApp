import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'auth_repository.dart';
import 'core_theme.dart';
import 'favoritos_provider.dart';
import 'favoritos_screen.dart';
import 'vacante_card.dart';
import 'vacante_detail_screen.dart';
import 'vacante_form_screen.dart';
import 'vacante_model.dart';
import 'vacante_repository.dart';

class VacantesScreen extends StatefulWidget {
  final String? tipoInicial;

  const VacantesScreen({super.key, this.tipoInicial});

  @override
  State<VacantesScreen> createState() => _VacantesScreenState();
}

class _VacantesScreenState extends State<VacantesScreen> {
  final VacanteRepository _repository = VacanteRepository();
  final AuthRepository _auth = AuthRepository();
  final TextEditingController _buscador = TextEditingController();
  List<Vacante> _vacantes = [];
  bool _cargando = true;
  bool _esAdmin = false;
  String? _error;
  String _texto = '';
  String? _tipo;

  @override
  void initState() {
    super.initState();
    _tipo = widget.tipoInicial;
    _cargar();
    _verificarAdmin();
  }

  @override
  void dispose() {
    _buscador.dispose();
    super.dispose();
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
      debugPrint('Error al cargar oportunidades: $e');
      if (!mounted) return;
      setState(
        () => _error =
            'No se pudieron cargar las oportunidades. Revisa tu conexión.',
      );
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  Future<void> _verificarAdmin() async {
    try {
      final admin = await _auth.esAdmin();
      if (!mounted) return;
      setState(() => _esAdmin = admin);
    } catch (e) {
      debugPrint('No se pudo verificar el rol: $e');
    }
  }

  Future<void> _nueva() async {
    final cambio = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => const VacanteFormScreen()),
    );
    if (cambio == true && mounted) _cargar();
  }

  Future<void> _cargarEjemplos() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await _repository.cargarEjemplos();
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(content: Text('Oportunidades de ejemplo cargadas.')),
      );
      _cargar();
    } catch (e) {
      debugPrint('Error al cargar ejemplos: $e');
      messenger.showSnackBar(
        const SnackBar(content: Text('No se pudieron cargar los ejemplos.')),
      );
    }
  }

  Future<void> _abrirDetalle(Vacante v) async {
    final cambio = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => VacanteDetailScreen(vacante: v, esAdmin: _esAdmin),
      ),
    );
    if (cambio == true && mounted) _cargar();
  }

  Widget _contenido(FavoritosProvider favoritos) {
    if (_cargando) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: AppSpacing.md),
              ElevatedButton(onPressed: _cargar, child: const Text('Reintentar')),
            ],
          ),
        ),
      );
    }
    if (_vacantes.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Todavía no hay oportunidades publicadas.',
                textAlign: TextAlign.center,
              ),
              if (_esAdmin) ...[
                const SizedBox(height: AppSpacing.md),
                ElevatedButton(
                  onPressed: _cargarEjemplos,
                  child: const Text('Cargar oportunidades de ejemplo'),
                ),
              ],
            ],
          ),
        ),
      );
    }
    final lista = VacanteRepository.filtrar(
      _vacantes,
      tipo: _tipo,
      busqueda: _texto,
    );
    if (lista.isEmpty) {
      return const Center(child: Text('No se encontraron resultados.'));
    }
    return RefreshIndicator(
      onRefresh: _cargar,
      child: ListView.builder(
        padding: const EdgeInsets.all(AppSpacing.md),
        itemCount: lista.length,
        itemBuilder: (context, i) {
          final v = lista[i];
          return VacanteCard(
            vacante: v,
            esFavorito: favoritos.esFavorito(v.id),
            onFavorito: () => alternarFavorito(context, v.id),
            onTap: () => _abrirDetalle(v),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final favoritos = context.watch<FavoritosProvider>();
    final guardadas = _vacantes.where((v) => favoritos.esFavorito(v.id)).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Oportunidades'),
        actions: [
          if (_esAdmin)
            IconButton(
              tooltip: 'Publicar oportunidad',
              icon: const Icon(Icons.add),
              onPressed: _nueva,
            ),
          IconButton(
            tooltip: 'Mis favoritos',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const FavoritosScreen(),
                ),
              );
            },
            icon: Badge(
              isLabelVisible: guardadas > 0,
              label: Text('$guardadas'),
              child: const Icon(Icons.favorite_border),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: TextField(
              controller: _buscador,
              onChanged: (v) => setState(() => _texto = v),
              decoration: const InputDecoration(
                hintText: 'Buscar por puesto, empresa o ciudad',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              children: [
                _chip('Todas', null),
                for (final t in tiposOportunidad) _chip(t, t),
              ],
            ),
          ),
          Expanded(child: _contenido(favoritos)),
        ],
      ),
    );
  }

  Widget _chip(String texto, String? tipo) {
    final seleccionado = _tipo == tipo;
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.sm),
      child: FilterChip(
        label: Text(texto),
        selected: seleccionado,
        showCheckmark: false,
        labelStyle: TextStyle(
          color: seleccionado ? Colors.white : AppColors.primario,
        ),
        onSelected: (_) => setState(() => _tipo = tipo),
      ),
    );
  }
}
