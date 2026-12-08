import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Favoritos guardados por usuario en `usuarios/{uid}/favoritos/{idVacante}`.
class FavoritosRepository {
  CollectionReference<Map<String, dynamic>> _coleccion() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      throw StateError('No hay una sesión iniciada.');
    }
    return FirebaseFirestore.instance
        .collection('usuarios')
        .doc(uid)
        .collection('favoritos');
  }

  Future<Set<String>> obtenerIds() async {
    final snapshot = await _coleccion().get();
    return snapshot.docs.map((d) => d.id).toSet();
  }

  Future<void> agregar(String idVacante) async {
    await _coleccion().doc(idVacante).set({
      'guardadoEn': FieldValue.serverTimestamp(),
    });
  }

  Future<void> quitar(String idVacante) async {
    await _coleccion().doc(idVacante).delete();
  }
}
