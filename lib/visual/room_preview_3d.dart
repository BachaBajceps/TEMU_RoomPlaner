// Widok 3D. Scenę rysuje Three.js w małej przeglądarce.

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../model/furniture_catalog.dart';
import '../model/room_project.dart';
import 'motion_button.dart';

// Podgląd pokoju w 3D.
class RoomPreview3D extends StatefulWidget {
  const RoomPreview3D({super.key, required this.project});
  // Pokój do pokazania.
  final RoomProject project;

  @override
  State<RoomPreview3D> createState() => _RoomPreview3DState();
}

class _RoomPreview3DState extends State<RoomPreview3D> {
  // Wbudowana przeglądarka.
  WebViewController? _browser;
  // Czy scena jest gotowa?
  bool _ready = false;
  // Komunikat o błędzie.
  String? _error;

  // Otwórz podgląd.
  @override
  void initState() {
    super.initState();
    // Brak przeglądarki, np. w testach.
    if (WebViewPlatform.instance == null) {
      _error = 'Podgląd 3D wymaga WebView na Androidzie.';
      return;
    }
    _openPreview();
  }

  // Przygotuj przeglądarkę.
  Future<void> _openPreview() async {
    try {
      final browser = WebViewController();
      // Włącz JavaScript.
      await browser.setJavaScriptMode(JavaScriptMode.unrestricted);
      // Odbieraj wiadomości ze skryptu 3D.
      await browser.addJavaScriptChannel(
        'Preview',
        onMessageReceived: (message) {
          if (!mounted) return;
          // „ready” = gotowe. Inny tekst = błąd.
          if (message.message == 'ready') {
            setState(() => _ready = true);
          } else {
            _failed(message.message);
          }
        },
      );
      await browser.setNavigationDelegate(
        NavigationDelegate(
          // Strona wczytana: wyślij pokój.
          onPageFinished: (_) => _showRoom(browser),
          onWebResourceError: (error) {
            if (error.isForMainFrame == true) _failed(error.description);
          },
        ),
      );
      if (!mounted) return;
      setState(() => _browser = browser);
      // Otwórz stronę z plików aplikacji, bez internetu.
      await browser.loadFlutterAsset('assets/preview/index.html');
    } catch (error) {
      _failed(error);
    }
  }

  // Wyślij pokój i modele do skryptu.
  Future<void> _showRoom(WebViewController browser) async {
    if (!mounted) return;
    try {
      final room = widget.project;
      final models = <String, String>{};
      // Wczytaj tylko modele mebli, które są w pokoju.
      for (final item in furnitureCatalog) {
        if (!room.furniture.any((f) => f.kind == item.kind)) continue;
        final data = await rootBundle.load('assets/models/${item.kind}.glb');
        // Plik na tekst, żeby dało się go wysłać.
        models[item.kind] = base64Encode(Uint8List.sublistView(data));
      }
      if (!mounted) return;
      // Pokój na JSON.
      final scene = jsonEncode(room);
      // Wywołaj showRoom z pliku room.js.
      await browser.runJavaScript('showRoom($scene, ${jsonEncode(models)})');
    } catch (error) {
      _failed(error);
    }
  }

  // Zapisz błąd i pokaż komunikat.
  void _failed(Object error) {
    debugPrint('Podgląd 3D: $error');
    if (mounted) {
      setState(
        () => _error = 'Nie udało się otworzyć widoku 3D. Sprawdź obsługę WebGL w Android System WebView.',
      );
    }
  }

  // Podpowiedź, scena i wymiary.
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Row(
        children: [
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Przeciągnij, aby obrócić. Uszczypnij, aby przybliżyć.',
            ),
          ),
          // Ruch telefonu obraca kamerę.
          MotionButton(
            onMove: (yaw, tilt) {
              if (_ready) _browser?.runJavaScript('turnCamera($yaw, $tilt)');
            },
          ),
        ],
      ),
      Expanded(
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Błąd zamiast sceny.
            if (_error != null)
              Center(child: Text(_error!, textAlign: TextAlign.center))
            else ...[
              // Scena 3D.
              if (_browser != null) WebViewWidget(controller: _browser!),
              // Napis, dopóki modele się wczytują.
              if (!_ready) const Center(child: Text('Wczytywanie modeli…')),
            ],
          ],
        ),
      ),
      // Powierzchnia i wymiary pokoju.
      Text(
        '${widget.project.floorArea.toStringAsFixed(2)} m² · ${widget.project.width.toStringAsFixed(1)} × ${widget.project.depth.toStringAsFixed(1)} m',
      ),
    ],
  );
}
