import 'package:cloud_firestore/cloud_firestore.dart';

import 'servicio_model.dart';
import 'servicios_data.dart';

/// Acceso a la colección `Servicio` de Firestore (CRUD completo).
class ServicioRepository {
  final CollectionReference<Map<String, dynamic>> _servicios = FirebaseFirestore
      .instance
      .collection('Servicio');

  // Consultar (ordenados por categoría y luego por nombre)
  Future<List<Servicio>> obtenerServicios() async {
    final snapshot = await _servicios.get();
    final lista = snapshot.docs
        .map((doc) => Servicio.fromMap(doc.id, doc.data()))
        .toList();
    int posicion(Servicio s) {
      final i = categoriasServicio.indexOf(s.categoria);
      return i == -1 ? categoriasServicio.length : i;
    }

    lista.sort((a, b) {
      final porCategoria = posicion(a).compareTo(posicion(b));
      return porCategoria != 0 ? porCategoria : a.nombre.compareTo(b.nombre);
    });
    return lista;
  }

  // Crear
  Future<void> crearServicio(Servicio servicio) async {
    await _servicios.add(servicio.toMap());
  }

  // Actualizar
  Future<void> actualizarServicio(Servicio servicio) async {
    await _servicios.doc(servicio.id).update(servicio.toMap());
  }

  // Eliminar
  Future<void> eliminarServicio(String id) async {
    await _servicios.doc(id).delete();
  }

  /// Sube los servicios de ejemplo (solo para el administrador).
  /// Usa el id de cada ejemplo, así que repetirlo no duplica registros.
  Future<void> cargarEjemplos() async {
    final batch = FirebaseFirestore.instance.batch();
    for (final s in serviciosSemilla) {
      batch.set(_servicios.doc(s.id), s.toMap());
    }
    await batch.commit();
  }

  /// Filtro por categoría (null = todas).
  static List<Servicio> filtrar(List<Servicio> lista, {String? categoria}) {
    if (categoria == null) return lista;
    return lista.where((s) => s.categoria == categoria).toList();
  }
}
