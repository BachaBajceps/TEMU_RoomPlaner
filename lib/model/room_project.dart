// Dane aplikacji: mebel i pokój.

import 'dart:math' as math;
import 'dart:ui';

import 'package:uuid/uuid.dart';

part 'room_geometry.dart';

// Losowy, niepowtarzalny numer.
String newId() => const Uuid().v4();

// Jeden mebel w pokoju.
class Furniture {
  const Furniture({
    required this.id,
    required this.kind,
    required this.x,
    required this.y,
    required this.width,
    required this.depth,
    required this.height,
    this.rotation = 0,
    this.color = 0xffb99b7c,
    this.material = 'Drewno',
    this.price,
    this.product,
  });

  // Numer mebla.
  final String id;
  // Rodzaj, np. 'bed'.
  final String kind;
  // Środek mebla i wymiary, w metrach.
  final double x, y, width, depth, height;

  // Obrót w radianach. 90° to pi / 2.
  final double rotation;
  // Kolor i materiał.
  final int color;
  final String material;
  // Cena w groszach. Null = brak ceny, 0 = za darmo.
  final int? price;
  // Nazwa produktu ze sklepu.
  final String? product;

  // Prostokąt, który mebel zajmuje na podłodze.
  Rect get bounds {
    // Czy stoi bokiem?
    final sideways = (rotation / (math.pi / 2)).round().isOdd;
    return Rect.fromCenter(
      center: Offset(x, y),
      // Bokiem: zamień szerokość z głębokością.
      width: sideways ? depth : width,
      height: sideways ? width : depth,
    );
  }

  // Kopia mebla ze zmienionymi polami.
  Furniture copyWith({
    double? x,
    double? y,
    double? rotation,
    int? price,
    String? product,
  }) => Furniture(
    id: id,
    kind: kind,
    x: x ?? this.x,
    y: y ?? this.y,
    width: width,
    depth: depth,
    height: height,
    rotation: rotation ?? this.rotation,
    color: color,
    material: material,
    price: price ?? this.price,
    product: product ?? this.product,
  );

  // Mebel na JSON, do zapisu w bazie.
  Map<String, Object> toJson() => {
    'id': id,
    'kind': kind,
    'x': x,
    'y': y,
    'width': width,
    'depth': depth,
    'height': height,
    'rotation': rotation,
    'color': color,
    'material': material,
    // ? = nie zapisuj, jeśli puste.
    'price': ?price,
    'product': ?product,
  };
  // JSON z bazy na mebel.
  factory Furniture.fromJson(Map<String, dynamic> json) => Furniture(
    id: json['id'],
    kind: json['kind'],
    x: json['x'].toDouble(),
    y: json['y'].toDouble(),
    width: json['width'].toDouble(),
    depth: json['depth'].toDouble(),
    height: json['height'].toDouble(),
    rotation: json['rotation'].toDouble(),
    color: json['color'],
    material: json['material'],
    price: json['price'],
    product: json['product'],
  );
}

// Pokój z meblami.
class RoomProject {
  RoomProject({
    required this.id,
    required this.name,
    // Nowy pokój: 4 × 4 m, wysokość 2,7 m.
    this.width = 4,
    this.depth = 4,
    this.height = 2.7,
    List<Furniture> furniture = const [],
    // Listy nie da się zmienić z zewnątrz.
  }) : furniture = List.unmodifiable(furniture);

  // Numer i nazwa.
  final String id, name;
  // Wymiary w metrach.
  final double width, depth, height;
  // Meble w pokoju.
  final List<Furniture> furniture;

  // Suma cen w groszach.
  int get total => furniture.fold(0, (sum, item) => sum + (item.price ?? 0));
  // Ile mebli nie ma ceny.
  int get missing => furniture.where((item) => item.price == null).length;

  // Powierzchnia podłogi.
  double get floorArea => width * depth;

  // Kopia pokoju ze zmienionymi polami.
  RoomProject copyWith({
    String? name,
    double? width,
    double? depth,
    double? height,
    List<Furniture>? furniture,
  }) => RoomProject(
    id: id,
    name: name ?? this.name,
    width: width ?? this.width,
    depth: depth ?? this.depth,
    height: height ?? this.height,
    furniture: furniture ?? this.furniture,
  );

  // Pokój na JSON. Używa go baza i widok 3D.
  Map<String, Object> toJson() => {
    'id': id,
    'name': name,
    'width': width,
    'depth': depth,
    'height': height,
    'furniture': furniture.map((item) => item.toJson()).toList(),
  };

  // JSON z bazy na pokój.
  factory RoomProject.fromJson(Map<String, dynamic> json) => RoomProject(
    id: json['id'],
    name: json['name'],
    width: json['width'].toDouble(),
    depth: json['depth'].toDouble(),
    height: json['height'].toDouble(),
    furniture: [for (final item in json['furniture']) Furniture.fromJson(item)],
  );
}
