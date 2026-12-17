// Sprawdza, czy mebel się mieści i z niczym nie koliduje.

part of 'room_project.dart';

// Czy mebel może tu stać?
bool isValidPlacement(RoomProject room, Furniture item) {
  final bounds = item.bounds;
  // Mały zapas, bo mebel może dotykać ściany.
  const tolerance = 1e-8;
  // Za wysoki albo wystaje za ścianę? Nie może.
  if (!bounds.isFinite ||
      bounds.isEmpty ||
      item.height > room.height ||
      bounds.left < -tolerance ||
      bounds.top < -tolerance ||
      bounds.right > room.width + tolerance ||
      bounds.bottom > room.depth + tolerance) {
    return false;
  }
  // Czy nachodzi na inny mebel?
  return !room.furniture.any(
    // Siebie samego pomijamy.
    (other) =>
        other.id != item.id && other.bounds.overlaps(bounds.deflate(tolerance)),
  );
}

// Znajdź wolne miejsce. Null = brak.
Furniture? findFreeSpot(RoomProject room, Furniture item) {
  // Za wysoki do pokoju.
  if (item.height > room.height) return null;
  // Co ile metrów próbować. Duży pokój = większy krok.
  final step = math.max(.1, math.sqrt(room.width * room.depth / 10000));
  // Połowa mebla, bo liczymy od jego środka.
  final halfWidth = item.bounds.width / 2;
  final halfDepth = item.bounds.height / 2;

  // Lista miejsc do sprawdzenia, od ściany do ściany.
  Iterable<double> centers(double halfExtent, double roomExtent) sync* {
    final last = roomExtent - halfExtent;
    // Mebel szerszy niż pokój.
    if (last < halfExtent - 1e-8) return;
    for (var center = halfExtent; center < last; center += step) {
      yield center;
    }
    // Na końcu sprawdź miejsce przy samej ścianie.
    yield last;
  }

  // Próbuj rząd po rzędzie.
  final columns = centers(halfWidth, room.width).toList();
  for (final y in centers(halfDepth, room.depth)) {
    for (final x in columns) {
      final candidate = item.copyWith(x: x, y: y);
      // Pierwsze wolne miejsce wygrywa.
      if (isValidPlacement(room, candidate)) return candidate;
    }
  }
  // Nic nie znaleziono.
  return null;
}
