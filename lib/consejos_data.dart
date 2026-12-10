import 'consejo_model.dart';

/// Consejos de ejemplo. Los reales viven en Firestore (colección `Consejo`);
/// el administrador puede subir estos con el botón "Cargar ejemplos".
const List<Consejo> consejosSemilla = [
  Consejo(
    id: 'c1',
    orden: 1,
    iconoClave: 'busqueda',
    titulo: 'Antes de postularte',
    puntos: [
      'Lee la descripción completa y revisa que cumplas con la mayoría de los requisitos.',
      'Anota la fecha límite y no lo dejes para el último día.',
      'Investiga a qué se dedica la empresa u organización.',
    ],
  ),
  Consejo(
    id: 'c2',
    orden: 2,
    iconoClave: 'documento',
    titulo: 'Tu CV',
    puntos: [
      'Que ocupe una o dos páginas, con tus datos de contacto al día.',
      'Si aún no tienes experiencia, incluye proyectos escolares, servicio social o voluntariado.',
      'Adáptalo a cada vacante y revisa la ortografía antes de enviarlo.',
    ],
  ),
  Consejo(
    id: 'c3',
    orden: 3,
    iconoClave: 'entrevista',
    titulo: 'En la entrevista',
    puntos: [
      'Llega 10 minutos antes o conéctate con tiempo si es en línea.',
      'Prepara ejemplos concretos de lo que has logrado y cómo resolviste problemas.',
      'Lleva una o dos preguntas sobre el puesto o el equipo.',
    ],
  ),
  Consejo(
    id: 'c4',
    orden: 4,
    iconoClave: 'escuela',
    titulo: 'Si es una beca',
    puntos: [
      'Junta tus documentos con tiempo: constancia de estudios, identificación y comprobantes.',
      'En la carta de motivos explica tu meta y cómo te ayudaría la beca.',
    ],
  ),
  Consejo(
    id: 'c5',
    orden: 5,
    iconoClave: 'correo',
    titulo: 'Después de postularte',
    puntos: [
      'Envía un mensaje breve de agradecimiento después de la entrevista.',
      'Si no tienes respuesta en una o dos semanas, da seguimiento con cortesía.',
      'Lleva una lista de dónde te postulaste y en qué fecha.',
    ],
  ),
];
