import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'favoritos_repository.dart';
import 'vacante_model.dart';

/// Estado de favoritos del usuario. Guarda solo los ids; los datos de cada
/// oportunidad se leen de Firestore. Los cambios se persisten por usuario.
class FavoritosProvider extends ChangeNotifier {
  FavoritosProvider({FavoritosRepository? repository})
    : _repository = repository ?? FavoritosRepository();

  final FavoritosRepository _repository;
  final Set<String> _ids = {};

  Set<String> get ids => Set.unmodifiable(_ids);
  int get cantidad => _ids.length;

  bool esFavorito(String id) => _ids.contains(id);

  /// Compatibilidad con vistas que trabajan directamente con una vacante.
  void agregar(Vacante vacante) {
    if (_ids.add(vacante.id)) notifyListeners();
  }

  void quitar(Vacante vacante) {
    if (_ids.remove(vacante.id)) notifyListeners();
  }

  /// Descarga los favoritos del usuario con sesión iniciada.
  Future<void> cargar() async {
    try {
      final guardados = await _repository.obtenerIds();
      _ids
        ..clear()
        ..addAll(guardados);
      notifyListeners();
    } catch (e) {
      debugPrint('Error al cargar favoritos: $e');
    }
  }

  /// Agrega o quita un favorito. Actualiza la pantalla de inmediato y
  /// revierte el cambio si Firestore falla. Devuelve false si falló.
  Future<bool> alternar(Object vacanteOId) async {
    final id = vacanteOId is Vacante ? vacanteOId.id : vacanteOId.toString();
    final eraFavorito = esFavorito(id);
    if (eraFavorito) {
      _ids.remove(id);
    } else {
      _ids.add(id);
    }
    notifyListeners();
    try {
      if (eraFavorito) {
        await _repository.quitar(id);
      } else {
        await _repository.agregar(id);
      }
      return true;
    } catch (e) {
      debugPrint('Error al actualizar favorito: $e');
      if (eraFavorito) {
        _ids.add(id);
      } else {
        _ids.remove(id);
      }
      notifyListeners();
      return false;
    }
  }

  /// Limpia el estado local (al cerrar sesión). No borra datos de Firestore.
  void limpiar() {
    _ids.clear();
    notifyListeners();
  }
}

/// Alterna un favorito y avisa al usuario si no se pudo guardar.
Future<void> alternarFavorito(BuildContext context, String id) async {
  final messenger = ScaffoldMessenger.of(context);
  final provider = context.read<FavoritosProvider>();
  final ok = await provider.alternar(id);
  if (!ok) {
    messenger.showSnackBar(
      const SnackBar(content: Text('No se pudo actualizar tus favoritos.')),
    );
  }
}
