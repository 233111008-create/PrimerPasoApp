import 'package:cloud_firestore/cloud_firestore.dart';

import 'consejo_model.dart';
import 'consejos_data.dart';

/// Acceso a la colección `Consejo` de Firestore (CRUD completo).
class ConsejoRepository {
  final CollectionReference<Map<String, dynamic>> _consejos = FirebaseFirestore
      .instance
      .collection('Consejo');

  // Consultar (en el orden definido por el campo `orden`)
  Future<List<Consejo>> obtenerConsejos() async {
    final snapshot = await _consejos.orderBy('orden').get();
    return snapshot.docs
        .map((doc) => Consejo.fromMap(doc.id, doc.data()))
        .toList();
  }

  // Crear
  Future<void> crearConsejo(Consejo consejo) async {
    await _consejos.add(consejo.toMap());
  }

  // Actualizar
  Future<void> actualizarConsejo(Consejo consejo) async {
    await _consejos.doc(consejo.id).update(consejo.toMap());
  }

  // Eliminar
  Future<void> eliminarConsejo(String id) async {
    await _consejos.doc(id).delete();
  }

  /// Sube los consejos de ejemplo (solo para el administrador).
  /// Usa el id de cada ejemplo, así que repetirlo no duplica registros.
  Future<void> cargarEjemplos() async {
    final batch = FirebaseFirestore.instance.batch();
    for (final c in consejosSemilla) {
      batch.set(_consejos.doc(c.id), c.toMap());
    }
    await batch.commit();
  }
}
