import 'servicio_model.dart';
import 'servicios_data.dart';

/// Acceso al catálogo de servicios. Por ahora es una lista local; si después
/// se pasa a Firestore, solo cambia este archivo y no las pantallas.
class ServicioRepository {
  List<Servicio> obtenerServicios() => serviciosDisponibles;

  /// Filtro por categoría (null = todas).
  static List<Servicio> filtrar(List<Servicio> lista, {String? categoria}) {
    if (categoria == null) return lista;
    return lista.where((s) => s.categoria == categoria).toList();
  }
}
