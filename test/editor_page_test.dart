// Testy edytora pokoju.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:room_planer/editor/editor_page.dart';
import 'package:room_planer/model/room_project.dart';
import 'package:room_planer/storage/project_store.dart';

// Udawana baza. Trzyma pokoje w pamięci.
class _MemoryStore extends ProjectStore {
  final List<RoomProject> projects = [];
  @override
  Future<void> save(RoomProject project) async {
    projects.removeWhere((p) => p.id == project.id);
    projects.add(project);
  }
}

void main() {
  // Dodanie, cofnięcie i ponowienie zapisują się same.
  testWidgets('catalog changes, undo and redo are saved automatically', (
    tester,
  ) async {
    final store = _MemoryStore();
    await tester.pumpWidget(
      MaterialApp(
        home: EditorPage(
          project: RoomProject(id: '1', name: 'Pokój testowy'),
          onSave: store.save,
        ),
      ),
    );
    // Dodaj łóżko.
    await tester.tap(find.text('Meble'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Łóżko'));
    await tester.pumpAndSettle();
    // Łóżko jest zaznaczone i zapisane.
    expect(find.byTooltip('Obróć'), findsOneWidget);
    expect(store.projects.single.furniture.single.kind, 'bed');

    // Łóżko nie ma jeszcze ceny.
    await tester.tap(find.byTooltip('Suma cen mebli'));
    await tester.pumpAndSettle();
    expect(find.text('Bez wyceny: 1'), findsOneWidget);
    Navigator.pop(tester.element(find.text('Bez wyceny: 1')));
    await tester.pumpAndSettle();

    // Cofnij: łóżko znika.
    await tester.tap(find.byTooltip('Cofnij'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Obróć'), findsNothing);
    expect(store.projects.single.furniture, isEmpty);

    // Ponów: łóżko wraca.
    await tester.tap(find.byTooltip('Ponów'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Obróć'), findsOneWidget);
    expect(store.projects.single.furniture.single.kind, 'bed');
    expect(tester.takeException(), isNull);
  });

  // W wąskim pokoju łóżko samo się obraca.
  testWidgets('adding a bed tries a quarter turn in a narrow room', (
    tester,
  ) async {
    final store = _MemoryStore();
    await tester.pumpWidget(
      MaterialApp(
        home: EditorPage(
          project: RoomProject(
            id: 'narrow',
            name: 'Wąski pokój',
            width: 2,
            depth: 1.6,
          ),
          onSave: store.save,
        ),
      ),
    );

    // Dodaj łóżko.
    await tester.tap(find.text('Meble'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Łóżko'));
    await tester.pumpAndSettle();

    final project = store.projects.single;
    final bed = project.furniture.single;
    expect(bed.kind, 'bed');
    // 1.5708 to 90 stopni.
    expect(bed.rotation, closeTo(1.5708, .0001));
    expect(isValidPlacement(project, bed), isTrue);
    expect(find.byTooltip('Obróć'), findsOneWidget);
  });

  // Krzesło mieści się na styk.
  testWidgets('adding a chair fits an exact depth', (tester) async {
    final store = _MemoryStore();
    await tester.pumpWidget(
      MaterialApp(
        home: EditorPage(
          project: RoomProject(
            id: 'far-edge',
            name: 'Mały pokój',
            width: .49,
            depth: .5,
          ),
          onSave: store.save,
        ),
      ),
    );

    // Dodaj krzesło.
    await tester.tap(find.text('Meble'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Krzesło'));
    await tester.pumpAndSettle();

    final project = store.projects.single;
    final chair = project.furniture.single;
    expect(chair.kind, 'chair');
    // Stoi dokładnie między ścianami.
    expect(chair.y, closeTo(.25, .0001));
    expect(isValidPlacement(project, chair), isTrue);
  });

  // Po nieudanym zapisie można spróbować znowu.
  testWidgets('save can retry a failed autosave without losing the edit', (
    tester,
  ) async {
    RoomProject? saved;
    var failNext = true;

    await tester.pumpWidget(
      MaterialApp(
        home: EditorPage(
          project: RoomProject(id: 'retry', name: 'Pokój'),
          onSave: (snapshot) async {
            // Pierwszy zapis celowo się nie udaje.
            if (failNext) {
              failNext = false;
              throw StateError('Test write failed');
            }
            saved = snapshot;
          },
        ),
      ),
    );
    // Dodaj łóżko.
    await tester.tap(find.text('Meble'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Łóżko'));
    await tester.pumpAndSettle();

    // Widać błąd i nic nie zapisano.
    expect(find.textContaining('Nie udało się zapisać zmian'), findsOneWidget);
    expect(saved, isNull);

    // Drugi zapis się udaje.
    await tester.tap(find.byTooltip('Zapisz'));
    await tester.pumpAndSettle();

    expect(saved?.furniture.single.kind, 'bed');
    expect(tester.takeException(), isNull);
  });

  // Obrót telefonu nie resetuje widoku.
  testWidgets('editor keeps its view and controls after rotating', (
    tester,
  ) async {
    // Telefon pionowo.
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(420, 850);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: EditorPage(
          project: RoomProject(id: 'rotation', name: 'Pokój'),
          onSave: _MemoryStore().save,
        ),
      ),
    );
    // Przejdź do 3D.
    await tester.tap(find.text('Widok 3D'));
    await tester.pumpAndSettle();

    // Obróć telefon poziomo.
    tester.view.physicalSize = const Size(850, 360);
    await tester.pumpAndSettle();

    // Dalej widać 3D i przyciski.
    expect(find.text('Widok 3D'), findsOneWidget);
    expect(
      find.text('Przeciągnij, aby obrócić. Uszczypnij, aby przybliżyć.'),
      findsOneWidget,
    );
    expect(find.text('Meble'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
