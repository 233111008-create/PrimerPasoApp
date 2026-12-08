import 'package:flutter/material.dart';

import 'servicio_model.dart';

/// Catálogo de la tienda. Vive en la app (no en Firestore), igual que el
/// carrito. Los precios son de ejemplo.
const List<Servicio> serviciosDisponibles = [
  Servicio(
    id: 's1',
    nombre: 'Revisión de CV',
    categoria: 'Documentos',
    descripcion:
        'Un asesor revisa tu CV y te devuelve comentarios claros para mejorarlo antes de enviarlo a una vacante.',
    duracion: 'Entrega en 48 horas',
    precio: 149,
    icono: Icons.description_outlined,
    incluye: [
      'Revisión de redacción y ortografía',
      'Sugerencias para destacar tus proyectos',
      'Una ronda de correcciones',
    ],
  ),
  Servicio(
    id: 's2',
    nombre: 'CV con diseño profesional',
    categoria: 'Documentos',
    descripcion:
        'Pasamos tu información a una plantilla moderna, fácil de leer y pensada para reclutadores.',
    duracion: 'Entrega en 3 días',
    precio: 249,
    icono: Icons.design_services_outlined,
    incluye: [
      'Plantilla moderna de una página',
      'Archivo editable y en PDF',
      'Adaptado a la vacante que elijas',
    ],
  ),
  Servicio(
    id: 's3',
    nombre: 'Carta de motivos para becas',
    categoria: 'Documentos',
    descripcion:
        'Te ayudamos a escribir una carta de motivos clara y convincente para tu solicitud de beca.',
    duracion: 'Entrega en 3 días',
    precio: 179,
    icono: Icons.edit_note,
    incluye: [
      'Estructura paso a paso',
      'Revisión de ortografía y estilo',
      'Adaptada a la beca que elijas',
    ],
  ),
  Servicio(
    id: 's4',
    nombre: 'Perfil de LinkedIn',
    categoria: 'Documentos',
    descripcion:
        'Revisamos tu perfil para que los reclutadores te encuentren y entiendan rápido qué sabes hacer.',
    duracion: 'Entrega en 48 horas',
    precio: 99,
    icono: Icons.person_search_outlined,
    incluye: [
      'Revisión de foto, titular y extracto',
      'Palabras clave para tu área',
      'Consejos para conectar con reclutadores',
    ],
  ),
  Servicio(
    id: 's5',
    nombre: 'Simulacro de entrevista',
    categoria: 'Entrevistas',
    descripcion:
        'Practica con un asesor una entrevista como las reales y recibe retroalimentación al terminar.',
    duracion: 'Sesión de 45 minutos en línea',
    precio: 199,
    icono: Icons.record_voice_over_outlined,
    incluye: [
      'Preguntas frecuentes de reclutadores',
      'Retroalimentación al final de la sesión',
      'Guía de respuestas en PDF',
    ],
  ),
  Servicio(
    id: 's6',
    nombre: 'Entrevista en inglés',
    categoria: 'Entrevistas',
    descripcion:
        'Simulacro de entrevista en inglés para vacantes que lo piden. Ideal si tu nivel es básico o intermedio.',
    duracion: 'Sesión de 45 minutos en línea',
    precio: 249,
    icono: Icons.translate,
    incluye: [
      'Preguntas comunes en inglés',
      'Frases útiles para presentarte',
      'Retroalimentación de pronunciación',
    ],
  ),
  Servicio(
    id: 's7',
    nombre: 'Curso de Excel básico',
    categoria: 'Cursos',
    descripcion:
        'Aprende lo que más piden en un primer empleo de oficina: fórmulas, tablas y gráficas sencillas.',
    duracion: '6 horas en línea',
    precio: 299,
    icono: Icons.table_chart_outlined,
    incluye: [
      'Fórmulas y tablas básicas',
      'Ejercicios prácticos',
      'Constancia de participación',
    ],
  ),
  Servicio(
    id: 's8',
    nombre: 'Atención a clientes',
    categoria: 'Cursos',
    descripcion:
        'Curso corto para atender a clientes por teléfono, chat y en persona con seguridad y buen trato.',
    duracion: '4 horas en línea',
    precio: 249,
    icono: Icons.support_agent,
    incluye: [
      'Comunicación clara y amable',
      'Cómo manejar quejas',
      'Constancia de participación',
    ],
  ),
  Servicio(
    id: 's9',
    nombre: 'Taller de habilidades blandas',
    categoria: 'Cursos',
    descripcion:
        'Trabajo en equipo, comunicación y manejo del tiempo: lo que más valoran las empresas en un primer empleo.',
    duracion: '3 horas en línea',
    precio: 199,
    icono: Icons.groups_outlined,
    incluye: [
      'Dinámicas en equipo',
      'Ejemplos para usar en tu entrevista',
      'Constancia de participación',
    ],
  ),
];
