// Lista mebli, które można wstawić.

import 'room_project.dart';

// Wzór mebla: nazwa, wymiary i kolor.
class CatalogItem {
  const CatalogItem(
    this.kind,
    this.label,
    this.width,
    this.depth,
    this.height,
    this.color,
  );
  // Kod (np. 'bed') i polska nazwa.
  final String kind, label;
  // Wymiary w metrach.
  final double width, depth, height;
  final int color;
  // Utwórz mebel według wzoru.
  Furniture makeFurniture(double x, double y) => Furniture(
    // Każdy mebel ma własny numer.
    id: newId(),
    kind: kind,
    x: x,
    y: y,
    width: width,
    depth: depth,
    height: height,
    color: color,
  );
}

// Kolejność: kod, nazwa, szerokość, głębokość, wysokość, kolor.
const furnitureCatalog = <CatalogItem>[
  CatalogItem('bed', 'Łóżko', 1.6, 2.0, 0.55, 0xffbdac9e),
  CatalogItem('desk', 'Biurko', 1.2, 0.6, 0.75, 0xffb69571),
  CatalogItem('wardrobe', 'Szafa', 1.2, 0.6, 2.0, 0xffad8b6a),
  CatalogItem('chair', 'Krzesło', 0.48, 0.5, 0.9, 0xff71847c),
  CatalogItem('sofa', 'Sofa', 2.0, 0.9, 0.85, 0xffa9a9a2),
  CatalogItem('table', 'Stół', 1.4, 0.8, 0.75, 0xffbd9d7c),
  CatalogItem('lamp', 'Lampa', 0.35, 0.35, 1.6, 0xffd7bf82),
  CatalogItem('shelf', 'Regał', 0.8, 0.35, 1.8, 0xffb39272),
];

// Kod na nazwę: 'bed' -> „Łóżko”.
String furnitureLabel(String kind, {String? fallback}) =>
    furnitureCatalog.where((item) => item.kind == kind).firstOrNull?.label ??
    fallback ??
    kind;
