// Testy ofert i cen. Nie używają internetu.

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:room_planer/commerce/ikea_catalog_client.dart';
import 'package:room_planer/commerce/offer_picker_screen.dart';
import 'package:room_planer/commerce/product_offers.dart';
import 'package:room_planer/model/furniture_catalog.dart';
import 'package:room_planer/model/room_project.dart';

// Udawana IKEA. Test sam decyduje, co odpowie.
class _Client implements IkeaCatalogClient {
  final response = Completer<List<ProductOffer>>();
  @override
  Future<List<ProductOffer>> fetch(String kind) => response.future;
}

void main() {
  // Biurko do testów.
  final desk = furnitureCatalog[1].makeFurniture(1, 1);
  // Dobra kategoria i złote zamienione na grosze.
  test(
    'IKEA request uses the right category and converts PLN to grosze',
    () async {
      final offers = await http.runWithClient(
        () => const IkeaCatalogClient().fetch('desk'),
        // Udawana odpowiedź serwera.
        () => MockClient((request) async {
          // 20649 to biurka.
          expect(request.url.queryParameters['category'], '20649');
          return http.Response(
            '''{"productListPage":{"productWindow":[
          {"name":"TEST","typeName":"biurko","pipUrl":"https://www.ikea.com/pl/pl/p/test/",
           "salesPrice":{"currencyCode":"PLN","numeral":129.99}},
          {"name":"OTHER","salesPrice":{"currencyCode":"EUR","numeral":99}}]}}''',
            200,
          );
        }),
      );
      // Zostaje tylko produkt w złotych.
      expect(offers.single.priceGrosze, 12999);
      expect(offers.single.name, 'TEST biurko');
    },
  );

  // Ładowanie, brak internetu, ceny zapasowe i ponowienie.
  testWidgets('loading, network failure, offline offer and retry', (
    tester,
  ) async {
    final client = _Client();
    await tester.pumpWidget(
      MaterialApp(
        home: OfferPickerScreen(furniture: desk, client: client),
      ),
    );
    // Widać ładowanie.
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    // Udajemy brak internetu.
    client.response.completeError(const SocketException('No network'));
    await tester.pumpAndSettle();
    expect(find.text('Brak połączenia z internetem.'), findsOneWidget);
    // Jest cena zapasowa.
    expect(find.textContaining('LAGKAPTEN'), findsOneWidget);
    // Internet wraca.
    final online = _Client();
    await tester.pumpWidget(
      MaterialApp(
        home: OfferPickerScreen(furniture: desk, client: online),
      ),
    );
    // Kliknij „Odśwież”.
    await tester.tap(find.byTooltip('Odśwież oferty'));
    await tester.pump();
    // Serwer zwraca pustą listę.
    online.response.complete([]);
    await tester.pumpAndSettle();
    expect(find.text('Brak pasujących ofert.'), findsOneWidget);
    // Stary błąd zniknął.
    expect(find.text('Brak połączenia z internetem.'), findsNothing);
  });

  // Serwer milczy, ale własną cenę da się wpisać.
  testWidgets('timeout still allows manual pricing', (tester) async {
    final client = _Client();
    Furniture? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await Navigator.push<Furniture>(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        OfferPickerScreen(furniture: desk, client: client),
                  ),
                );
              },
              child: const Text('Cena'),
            ),
          ),
        ),
      ),
    );
    // Otwórz ekran ofert.
    await tester.tap(find.text('Cena'));
    await tester.pump();
    // Udajemy za długie czekanie.
    client.response.completeError(TimeoutException('timeout'));
    await tester.pumpAndSettle();
    expect(find.text('Serwer IKEA nie odpowiada.'), findsOneWidget);
    // Wpisz 79,99 zł.
    await tester.tap(find.text('Wpisz własną cenę'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '79,99');
    await tester.tap(find.text('Zapisz'));
    await tester.pumpAndSettle();
    // Wróciła dobra cena dla tego samego mebla.
    expect(result?.price, 7999);
    expect(result?.id, desk.id);
  });
}
