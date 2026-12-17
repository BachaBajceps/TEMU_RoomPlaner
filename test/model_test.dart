// Testy pokoju i mebli.

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:room_planer/model/furniture_catalog.dart';
import 'package:room_planer/model/room_project.dart';

void main() {
  // Pokój 4 × 4 m i łóżko.
  final room = RoomProject(id: '1', name: 'Salon');
  final bed = furnitureCatalog.first.makeFurniture(.8, 1);
  // Meble mogą się stykać, ale nie mogą na siebie wchodzić.
  test(
    'edges may touch, overlapping and out-of-room positions are rejected',
    () {
      // W pokoju stoi już łóżko.
      final occupied = room.copyWith(furniture: [bed]);
      final other = furnitureCatalog.first.makeFurniture(2.4, 1);
      // Obok: dobrze. Trochę bliżej: kolizja.
      expect(isValidPlacement(occupied, other), isTrue);
      expect(isValidPlacement(occupied, other.copyWith(x: 2.3)), isFalse);
      expect(
        // Obrócone wystaje za ścianę.
        isValidPlacement(occupied, bed.copyWith(rotation: pi / 2)),
        isFalse,
      );
      expect(
        // Po odsunięciu już się mieści.
        isValidPlacement(occupied, bed.copyWith(x: 1, rotation: pi / 2)),
        isTrue,
      );
      // Za niski pokój: brak miejsca.
      expect(findFreeSpot(room.copyWith(height: .4), bed), isNull);
    },
  );
  // Cena 0 zł to nie to samo co brak ceny.
  test('free and unpriced furniture remain distinct after loading', () {
    final items = [
      // Bez ceny, za darmo i za 79,99 zł.
      bed,
      furnitureCatalog[1].makeFurniture(3, 1).copyWith(price: 0),
      furnitureCatalog[3]
          .makeFurniture(3, 2)
          .copyWith(price: 7999, product: 'Krzesło'),
    ];
    // Zapisz do JSON i wczytaj z powrotem.
    final saved = RoomProject.fromJson(
      room.copyWith(furniture: items).toJson(),
    );
    // Dane są takie same.
    expect(saved.total, 7999);
    expect(saved.missing, 1);
    expect(saved.furniture.last.product, 'Krzesło');
  });
}
