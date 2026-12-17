// Ekran wyboru ceny mebla.

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import '../model/furniture_catalog.dart';
import '../model/room_project.dart';
import '../shared/project_dialogs.dart';
import 'ikea_catalog_client.dart';
import 'money.dart';
import 'product_offers.dart';

// Ekran z ofertami dla jednego mebla.
class OfferPickerScreen extends StatefulWidget {
  const OfferPickerScreen({
    super.key,
    required this.furniture,
    this.client = const IkeaCatalogClient(),
  });
  // Mebel, któremu wybieramy cenę.
  final Furniture furniture;
  // Skąd brać oferty. W testach można podmienić.
  final IkeaCatalogClient client;

  @override
  State<OfferPickerScreen> createState() => _OfferPickerScreenState();
}

class _OfferPickerScreenState extends State<OfferPickerScreen> {
  // Oferty z internetu. Null = brak.
  List<ProductOffer>? _online;
  // Czy trwa pobieranie?
  bool _loading = false;
  // Komunikat o błędzie.
  String? _error;
  // Tekst z wyszukiwarki.
  String _query = '';

  // Po otwarciu ekranu od razu pobierz oferty.
  @override
  void initState() {
    super.initState();
    _load();
  }

  // Pobierz oferty z IKEA.
  Future<void> _load() async {
    // Włącz ładowanie, skasuj stary błąd.
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      // Zapytaj IKEA.
      _online = await widget.client.fetch(widget.furniture.kind);
    } on SocketException {
      // Nie ma internetu.
      _error = 'Brak połączenia z internetem.';
    } on TimeoutException {
      // Za długo czekamy.
      _error = 'Serwer IKEA nie odpowiada.';
    } on http.ClientException {
      // Błąd połączenia.
      _error = 'Nie udało się połączyć z IKEA.';
    } catch (_) {
      // Dziwna odpowiedź serwera.
      _error = 'Nie udało się odczytać oferty IKEA.';
    } finally {
      // Po błędzie pokaż ceny zapasowe.
      if (_error != null) _online = null;
      // Wyłącz ładowanie.
      if (mounted) setState(() => _loading = false);
    }
  }

  // Wpisz własną cenę.
  Future<void> _manual() async {
    // Pokaż okienko z polem.
    final input = await textDialog(
      context,
      'Własna cena',
      'Cena w zł',
      moneyInput(widget.furniture.price),
    );
    // Kliknięto „Anuluj”.
    if (input == null || !mounted) return;
    // Tekst na grosze.
    final price = parseMoneyGrosze(input);
    // Zła cena: pokaż błąd.
    if (price == null) {
      showError(context, 'Wpisz poprawną cenę, np. 79,99.');
      return;
    }
    // Wróć i oddaj mebel z nową ceną.
    Navigator.pop(
      context,
      widget.furniture.copyWith(price: price, product: 'Własna cena'),
    );
  }

  // Otwórz produkt w przeglądarce.
  Future<void> _open(ProductOffer offer) async {
    try {
      if (await launchUrl(
        Uri.parse(offer.url),
        mode: LaunchMode.externalApplication,
      )) {
        return;
      }
    } catch (_) {
      // Brak przeglądarki. Błąd pokaże się niżej.
    }
    // Nie udało się otworzyć.
    if (mounted) showError(context, 'Nie udało się otworzyć sklepu.');
  }

  // Wygląd ekranu.
  @override
  Widget build(BuildContext context) {
    final item = widget.furniture;
    // Oferty z internetu, a jak ich nie ma, to zapasowe.
    final offers = (_online ?? productOffers)
        .where(
          // Tylko ten rodzaj mebla i pasująca nazwa.
          (offer) =>
              offer.kind == item.kind &&
              offer.name.toLowerCase().contains(_query),
        )
        .toList();
    return Scaffold(
      appBar: AppBar(title: Text('Cena · ${furnitureLabel(item.kind)}')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Przycisk własnej ceny.
            FilledButton.tonalIcon(
              onPressed: _manual,
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Wpisz własną cenę'),
            ),
            const SizedBox(height: 16),
            // Wyszukiwarka.
            TextField(
              onChanged: (value) =>
                  setState(() => _query = value.trim().toLowerCase()),
              decoration: const InputDecoration(
                labelText: 'Szukaj po nazwie',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            // Nagłówek listy, błąd i przycisk odświeżania.
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                _online == null
                    ? 'Ceny przykładowe · 09.11.2026'
                    : 'Oferty IKEA',
              ),
              subtitle: Text(_error ?? 'Dotknij produktu, aby przypisać cenę.'),
              trailing: IconButton(
                tooltip: 'Odśwież oferty',
                onPressed: _loading ? null : _load,
                icon: const Icon(Icons.refresh),
              ),
            ),
            // Pasek ładowania.
            if (_loading) const LinearProgressIndicator(),
            // Nic nie znaleziono.
            if (!_loading && offers.isEmpty)
              const Text('Brak pasujących ofert.'),
            // Jedna karta na każdą ofertę.
            for (final offer in offers)
              Card(
                child: ListTile(
                  title: Text(offer.name),
                  subtitle: Text(formatPln(offer.priceGrosze)),
                  // Dotknięcie wybiera tę cenę.
                  onTap: () => Navigator.pop(
                    context,
                    item.copyWith(
                      price: offer.priceGrosze,
                      product: offer.name,
                    ),
                  ),
                  // Ikona otwiera sklep.
                  trailing: IconButton(
                    tooltip: 'Otwórz sklep',
                    icon: const Icon(Icons.open_in_new),
                    onPressed: () => _open(offer),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
