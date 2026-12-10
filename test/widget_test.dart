// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:primer_paso/favoritos_provider.dart';
import 'package:primer_paso/favoritos_repository.dart';
import 'package:primer_paso/vacante_model.dart';

class _RepositorioFavoritosPrueba extends FavoritosRepository {
  final Set<String> ids = {};

  @override
  Future<Set<String>> obtenerIds() async => Set<String>.from(ids);

  @override
  Future<void> agregar(String idVacante) async {
    ids.add(idVacante);
  }

  @override
  Future<void> quitar(String idVacante) async {
    ids.remove(idVacante);
  }
}

void main() {
  test('Favoritos se pueden guardar y quitar', () async {
    final provider = FavoritosProvider(
      repository: _RepositorioFavoritosPrueba(),
    );
    final vacante = Vacante(
      id: 'v-1',
      titulo: 'Desarrollador Flutter',
      empresa: 'Primer Paso',
      tipo: 'Vacante',
      modalidad: 'Remoto',
      ubicacion: 'México',
      apoyo: 'Sueldo competitivo',
      fechaLimite: '2026-12-31',
      descripcion: 'Trabajo para desarrollador móvil.',
      requisitos: ['Flutter', 'Dart'],
    );

    expect(provider.cantidad, 0);

    provider.agregar(vacante);
    expect(provider.cantidad, 1);
    expect(provider.esFavorito(vacante.id), isTrue);

    await provider.alternar(vacante);
    expect(provider.cantidad, 0);
    expect(provider.esFavorito(vacante.id), isFalse);
  });
}
