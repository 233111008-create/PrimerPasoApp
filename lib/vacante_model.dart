const List<String> tiposOportunidad = ['Vacante', 'Beca', 'Práctica'];
const List<String> modalidades = ['Presencial', 'Híbrido', 'Remoto'];

class Vacante {
  final String id;
  final String titulo;
  final String empresa;
  final String tipo;
  final String modalidad;
  final String ubicacion;
  final String apoyo;
  final String fechaLimite; // AAAA-MM-DD
  final String descripcion;
  final List<String> requisitos;
  final String? rutaImagen;

  const Vacante({
    required this.id,
    required this.titulo,
    required this.empresa,
    required this.tipo,
    required this.modalidad,
    required this.ubicacion,
    required this.apoyo,
    required this.fechaLimite,
    required this.descripcion,
    required this.requisitos,
    this.rutaImagen,
  });

  /// Días que faltan para la fecha límite (negativo si ya venció).
  /// Devuelve null si la fecha no tiene un formato válido.
  int? get diasRestantes {
    final fecha = DateTime.tryParse(fechaLimite);
    if (fecha == null) return null;
    final hoy = DateTime.now();
    return DateTime(
      fecha.year,
      fecha.month,
      fecha.day,
    ).difference(DateTime(hoy.year, hoy.month, hoy.day)).inDays;
  }

  Map<String, dynamic> toMap() {
    return {
      'titulo': titulo,
      'empresa': empresa,
      'tipo': tipo,
      'modalidad': modalidad,
      'ubicacion': ubicacion,
      'apoyo': apoyo,
      'fechaLimite': fechaLimite,
      'descripcion': descripcion,
      'requisitos': requisitos,
      'rutaImagen': rutaImagen,
    };
  }

  factory Vacante.fromMap(String id, Map<String, dynamic> data) {
    final imagen = (data['rutaImagen'] as String?)?.trim();
    return Vacante(
      id: id,
      titulo: data['titulo'] as String? ?? 'Sin título',
      empresa: data['empresa'] as String? ?? 'Sin empresa',
      tipo: data['tipo'] as String? ?? 'Vacante',
      modalidad: data['modalidad'] as String? ?? 'Presencial',
      ubicacion: data['ubicacion'] as String? ?? 'Sin ubicación',
      apoyo: data['apoyo'] as String? ?? 'No especificado',
      fechaLimite: data['fechaLimite'] as String? ?? '',
      descripcion: data['descripcion'] as String? ?? 'Sin descripción',
      requisitos: (data['requisitos'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      rutaImagen: (imagen == null || imagen.isEmpty) ? null : imagen,
    );
  }
}
