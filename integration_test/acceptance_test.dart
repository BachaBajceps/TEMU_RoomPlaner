// Testy na telefonie lub emulatorze.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:room_planer/commerce/ikea_catalog_client.dart';
import 'package:room_planer/account/account_session.dart';
import 'package:room_planer/visual/motion_button.dart';
import 'package:room_planer/editor/editor_page.dart';
import 'package:room_planer/model/room_project.dart';
import 'package:room_planer/projects/projects_controller.dart';
import 'package:room_planer/storage/project_store.dart';

void main() {
  // Włącz testy na urządzeniu.
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // Zmiany w edytorze trafiają do prawdziwej bazy.
  testWidgets('Edycja planu trafia do stanu aplikacji i bazy telefonu', (
    tester,
  ) async {
    // Osobny folder, żeby nie ruszać danych aplikacji.
    final dir = await Directory.systemTemp.createTemp('room-c-');
    final store = ProjectStore(directoryProvider: () async => dir);
    final controller = ProjectsController(store);
    addTearDown(controller.dispose);
    final room = RoomProject(id: 'test', name: 'Salon');
    await controller.save(room);
    await tester.pumpWidget(
      MaterialApp(
        home: EditorPage(project: room, onSave: controller.save),
      ),
    );
    // Dodaj łóżko.
    await tester.tap(find.text('Meble'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Łóżko'));
    await tester.pumpAndSettle();
    final id = controller.projects.single.furniture.single.id;
    // Obróć o 90°.
    await tester.tap(find.byTooltip('Obróć'));
    await tester.pumpAndSettle();
    final turned = controller.projects.single.furniture.single;
    expect(turned.rotation, closeTo(1.5708, .0001));
    // Przesuń palcem.
    await tester.drag(find.byKey(ValueKey(id)), const Offset(60, 60));
    await tester.pumpAndSettle();
    expect(
      controller.projects.single.furniture.single.x,
      // Łóżko jest dalej w prawo.
      greaterThan(turned.x),
    );
    // Zapisz.
    await tester.tap(find.byTooltip('Zapisz'));
    await tester.pumpAndSettle();
    expect(controller.projects.single.furniture.single.kind, 'bed');
    // Wczytaj jeszcze raz i porównaj.
    final reopened = ProjectStore(directoryProvider: () async => dir);
    expect(
      (await reopened.load()).single.toJson(),
      controller.projects.single.toJson(),
    );
  });

  // Żyroskop i akcelerometr wysyłają dane.
  testWidgets('Oba czujniki dostarczają dane do sterowania kamerą', (
    tester,
  ) async {
    // Licznik odczytów.
    var samples = 0;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: MotionButton(
              onMove: (yaw, tilt) {
                // Licz tylko dobre odczyty.
                if (yaw.isFinite && tilt.isFinite) samples++;
              },
            ),
          ),
        ),
      ),
    );
    // Włącz czujniki.
    await tester.tap(find.byTooltip('Steruj ruchem telefonu'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Wyłącz sterowanie ruchem'), findsOneWidget);
    // Czekaj na odczyty, najwyżej 5 sekund.
    for (var i = 0; i < 50 && samples < 2; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(samples, greaterThan(0));
    // Wyłącz czujniki.
    await tester.tap(find.byTooltip('Wyłącz sterowanie ruchem'));
    await tester.pumpAndSettle();
    // Licznik już nie rośnie.
    final stopped = samples;
    await tester.pump(const Duration(milliseconds: 300));
    expect(samples, stopped);
  });

  // Tylko z lokalnym Firebase, nie na prawdziwych kontach.
  if (const bool.fromEnvironment('ROOM_AUTH_EMULATOR')) {
    testWidgets(
      'Firebase Auth aktualizuje globalną sesję po zalogowaniu i wylogowaniu',
      (tester) async {
        // Połącz się.
        final session = AccountSession();
        addTearDown(session.dispose);
        await session.initialize();
        final auth = session.auth!;
        // Upewnij się, że to testowy projekt.
        expect(auth.app.options.projectId, 'demo-room-planner');
        // Wymyśl nowy e-mail i hasło.
        final email =
            'room-${DateTime.now().microsecondsSinceEpoch}@example.test';
        final password = newId();
        // Załóż konto, wyloguj i zaloguj.
        await auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
        await auth.signOut();
        await auth.signInWithEmailAndPassword(email: email, password: password);
        await tester.pumpAndSettle();
        // Aplikacja wie, kto jest zalogowany.
        expect(session.user?.email, email);
        // Po wylogowaniu nie ma nikogo.
        await auth.signOut();
        await tester.pumpAndSettle();
        expect(session.user, isNull);
      },
    );
  }

  // Prawdziwe pobranie z IKEA. Potrzebny internet.
  if (const bool.fromEnvironment('ROOM_LIVE_IKEA')) {
    testWidgets('Pobranie ofert biurek z serwera IKEA', (tester) async {
      final offers = await const IkeaCatalogClient().fetch('desk');
      // Są oferty z ceną.
      expect(offers, isNotEmpty);
      expect(offers.first.priceGrosze, greaterThan(0));
    });
  }
}
