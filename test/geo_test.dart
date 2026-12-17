import 'package:flutter_test/flutter_test.dart';

import 'package:clima_sul/utils/geo.dart';

void main() {
  group('haversineKm', () {
    test('zero para o mesmo ponto', () {
      expect(haversineKm(-29.69, -51.14, -29.69, -51.14), closeTo(0, 0.001));
    });

    test('Novo Hamburgo ↔ São Leopoldo ≈ 7 km', () {
      final d = haversineKm(-29.6906, -51.1429, -29.7544, -51.1516);
      expect(d, greaterThan(5));
      expect(d, lessThan(10));
    });
  });

  group('nearestCityOf', () {
    test('devolve a cidade coberta mais próxima', () {
      final n = nearestCityOf(-29.6900, -51.1430);
      expect(n.city.id, 'novo_hamburgo');
      expect(n.distanceKm, lessThan(1));
    });

    test('longe da cobertura, ainda devolve a mais próxima', () {
      final n = nearestCityOf(-23.55, -46.63); // São Paulo
      // Cobertura Sul: a cidade coberta mais próxima de SP fica a ~290 km.
      expect(n.distanceKm, greaterThan(200));
      expect(n.distanceKm, lessThan(500));
      expect(n.city.id, isNotEmpty);
    });
  });

  group('mergeDetected', () {
    test('insere no início sem duplicar', () {
      expect(mergeDetected(['a', 'b'], 'a'), ['a', 'b']);
      expect(mergeDetected(['b'], 'a'), ['a', 'b']);
    });

    test('limita a 6 entradas', () {
      final merged = mergeDetected(['a', 'b', 'c', 'd', 'e', 'f'], 'g');
      expect(merged.length, 6);
      expect(merged.first, 'g');
      expect(merged.contains('f'), isFalse);
    });
  });
}
