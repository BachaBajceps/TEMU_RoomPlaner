// Pobiera produkty i ceny z IKEA.

import 'dart:convert';

import 'package:http/http.dart' as http;

import 'product_offers.dart';

// Klient API IKEA.
class IkeaCatalogClient {
  const IkeaCatalogClient();

  // Nasz rodzaj mebla -> numer kategorii w IKEA.
  static const _categories = {
    'bed': 'bm003',
    'desk': '20649',
    'wardrobe': '19053',
    'chair': '700676',
    'sofa': 'fu003',
    'table': '700675',
    'lamp': '10731',
    'shelf': '10382',
  };

  // Pobierz oferty dla mebla, np. 'desk'.
  Future<List<ProductOffer>> fetch(String kind) async {
    // Zbuduj adres zapytania. Chcemy 48 produktów.
    final uri = Uri.https(
      'sik.search.blue.cdtapps.com',
      '/pl/pl/product-list-page',
      {'category': _categories[kind]!, 'size': '48'},
    );
    // Wyślij zapytanie. Czekaj najwyżej 12 sekund.
    final response = await http
        .get(uri, headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 12));
    // 200 = OK. Inny kod to błąd.
    if (response.statusCode != 200) {
      throw http.ClientException('IKEA: ${response.statusCode}');
    }
    // Zamień odpowiedź (JSON) na dane.
    final data = jsonDecode(utf8.decode(response.bodyBytes));
    // Lista produktów z odpowiedzi.
    final items = data['productListPage']['productWindow'] as List;
    // Tu zbieramy dobre oferty.
    final offers = <ProductOffer>[];
    // Sprawdź każdy produkt.
    for (final item in items.whereType<Map>()) {
      final price = item['salesPrice'];
      final url = Uri.tryParse(item['pipUrl'] ?? '');
      // Brak ceny w zł lub linku do IKEA? Pomiń produkt.
      if (price is! Map ||
          price['currencyCode'] != 'PLN' ||
          price['numeral'] is! num ||
          price['numeral'] < 0 ||
          url == null ||
          url.scheme != 'https' ||
          url.host != 'www.ikea.com' ||
          item['name'] is! String) {
        continue;
      }
      // Czy to cena tylko dla IKEA Family?
      final tags = price['tags'];
      final family =
          price['tag'] == 'FAMILY_PRICE' ||
          tags == 'FAMILY_PRICE' ||
          (tags is List && tags.contains('FAMILY_PRICE'));
      // Dodaj ofertę do listy.
      offers.add(
        ProductOffer(
          kind: kind,
          name:
              "${item['name']} ${item['typeName'] ?? ''}${family ? ' (IKEA Family)' : ''}"
                  .trim(),
          url: url.toString(),
          // Złote na grosze.
          priceGrosze: (price['numeral'] * 100).round(),
        ),
      );
    }
    // Były produkty, ale żaden nie miał ceny: błąd.
    if (items.isNotEmpty && offers.isEmpty) {
      throw const FormatException('Brak cen w PLN');
    }
    return offers;
  }
}
