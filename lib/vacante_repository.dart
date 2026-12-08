import 'package:cloud_firestore/cloud_firestore.dart';

import 'vacante_model.dart';
import 'vacantes_semilla.dart';

/// Acceso a la colección `Vacante` de Firestore (CRUD completo).
class VacanteRepository {
  final CollectionReference<Map<String, dynamic>> _vacantes = FirebaseFirestore
      .instance
      .collection('Vacante');

  // Consultar
  Future<List<Vacante>> obtenerVacantes() async {
    final snapshot = await _vacantes.orderBy('fechaLimite').get();
    return snapshot.docs
        .map((doc) => Vacante.fromMap(doc.id, doc.data()))
        .toList();
  }

  // Crear
  Future<void> crearVacante(Vacante vacante) async {
    await _vacantes.add(vacante.toMap());
  }

  // Actualizar
  Future<void> actualizarVacante(Vacante vacante) async {
    await _vacantes.doc(vacante.id).update(vacante.toMap());
  }

  // Eliminar
  Future<void> eliminarVacante(String id) async {
    await _vacantes.doc(id).delete();
  }

  /// Sube las oportunidades de ejemplo (solo para el administrador).
  /// Usa el id de cada ejemplo, así que repetirlo no duplica registros.
  Future<void> cargarEjemplos() async {
    final batch = FirebaseFirestore.instance.batch();
    for (final v in vacantesSemilla) {
      batch.set(_vacantes.doc(v.id), v.toMap());
    }
    await batch.commit();
  }

  /// Filtro en memoria sobre la lista ya descargada.
  static List<Vacante> filtrar(
    List<Vacante> lista, {
    String? tipo,
    String busqueda = '',
  }) {
    final q = busqueda.trim().toLowerCase();
    return lista.where((v) {
      final coincideTipo = tipo == null || v.tipo == tipo;
      final coincideTexto =
          q.isEmpty ||
          v.titulo.toLowerCase().contains(q) ||
          v.empresa.toLowerCase().contains(q) ||
          v.ubicacion.toLowerCase().contains(q);
      return coincideTipo && coincideTexto;
    }).toList();
  }
}
