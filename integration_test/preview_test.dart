// Test widoku 3D na telefonie lub emulatorze.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:room_planer/model/furniture_catalog.dart';
import 'package:room_planer/model/room_project.dart';
import 'package:room_planer/visual/room_preview_3d.dart';

void main() {
  // Włącz testy na urządzeniu.
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // Wszystkie modele mebli się wczytują.
  testWidgets('Widok 3D wczytuje wszystkie osiem modeli z APK', (tester) async {
    // Pokój z każdym rodzajem mebla.
    final room = RoomProject(
      id: 'preview',
      name: 'Salon',
      width: 10,
      depth: 6,
      furniture: [
        // Ustaw meble w dwóch rzędach.
        for (var i = 0; i < furnitureCatalog.length; i++)
          furnitureCatalog[i].makeFurniture(
            1.25 + 2.5 * (i % 4),
            1.5 + 3.0 * (i ~/ 4),
          ),
      ],
    );
    // Pokaż widok 3D.
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: RoomPreview3D(project: room)),
      ),
    );
    // Czekaj, aż zniknie napis ładowania, najwyżej 20 sekund.
    final loading = find.text('Wczytywanie modeli…');
    for (var i = 0; i < 100 && loading.evaluate().isNotEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    // Wczytane i bez błędów.
    expect(loading, findsNothing);
    expect(find.textContaining('Nie udało'), findsNothing);
    expect(find.textContaining('wymaga WebView'), findsNothing);
    // Obróć scenę palcem.
    await tester.drag(find.byType(RoomPreview3D), const Offset(120, 0));
    await tester.pumpAndSettle();
  });
}
