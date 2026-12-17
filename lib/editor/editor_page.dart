// Główny ekran edycji pokoju.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../commerce/money.dart';
import '../commerce/offer_picker_screen.dart';
import '../model/furniture_catalog.dart';
import '../model/room_project.dart';
import '../shared/project_dialogs.dart';
import '../visual/room_preview_3d.dart';
import 'editor_layout.dart';
import 'furniture_catalog.dart';
import 'plan_canvas.dart';
import 'project_history.dart';

// Dwa widoki: plan 2D i podgląd 3D.
enum _EditorView { plan, preview }

// Edytor jednego pokoju.
class EditorPage extends StatefulWidget {
  const EditorPage({super.key, required this.project, required this.onSave});
  // Pokój do edycji.
  final RoomProject project;
  // Funkcja, która zapisuje pokój.
  final Future<void> Function(RoomProject) onSave;
  @override
  State<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends State<EditorPage> {
  // Historia zmian.
  late final _history = ProjectHistory(widget.project);
  // Pokój, który teraz widać.
  RoomProject get _project => _history.current;

  // Zaznaczony mebel.
  String? _selectedId;
  Furniture? get _selected =>
      _project.furniture.where((item) => item.id == _selectedId).firstOrNull;
  // Na start pokaż plan 2D.
  var _view = _EditorView.plan;

  // Ile zapisów jeszcze trwa.
  int _pendingSaves = 0;
  // Czy właśnie wychodzimy z ekranu?
  bool _leaving = false;

  // Zatwierdź zmianę i od razu ją zapisz.
  void _commit(RoomProject next) {
    // Nic się nie zmieniło albo ekran się zamyka.
    if (!mounted || _leaving || identical(_project, next)) return;
    setState(() => _history.commit(next));
    unawaited(_saveSnapshot(next));
  }

  // Zapisz pokój. Zwraca, czy się udało.
  Future<bool> _saveSnapshot(RoomProject snapshot) async {
    // Zaczynamy zapis.
    setState(() => _pendingSaves++);
    try {
      await widget.onSave(snapshot);
      return true;
    } catch (error) {
      // Pokaż błąd, jeśli nie trwa inny zapis.
      if (mounted && _pendingSaves == 1) {
        showError(context, 'Nie udało się zapisać zmian: $error');
      }
      return false;
    } finally {
      // Koniec zapisu.
      if (mounted) setState(() => _pendingSaves--);
    }
  }

  // Cofnij zmianę i zapisz.
  void _undo() {
    if (!_history.canUndo || _leaving) return;
    setState(() => _history.undo());
    unawaited(_saveSnapshot(_project));
  }

  // Ponów zmianę i zapisz.
  void _redo() {
    if (!_history.canRedo || _leaving) return;
    setState(() => _history.redo());
    unawaited(_saveSnapshot(_project));
  }

  // Przycisk dyskietki.
  Future<void> _save() async {
    if (_leaving) return;
    final saved = await _saveSnapshot(_project);
    if (!saved || !mounted) return;
    // Potwierdź zapis.
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Projekt zapisany lokalnie')));
  }

  // Wyjście: najpierw zapisz, potem zamknij.
  Future<void> _leave() async {
    if (_leaving) return;
    setState(() => _leaving = true);
    final saved = await _saveSnapshot(_project);
    if (!mounted) return;
    // Zapisane: wróć do listy. Błąd: zostań.
    if (saved) {
      Navigator.pop(context);
    } else {
      setState(() => _leaving = false);
    }
  }

  // Wybierz cenę dla zaznaczonego mebla.
  Future<void> _showOffers() async {
    final item = _selected;
    if (item == null) return;
    // Otwórz ekran ofert i czekaj na wynik.
    final updated = await Navigator.push<Furniture>(
      context,
      MaterialPageRoute(builder: (_) => OfferPickerScreen(furniture: item)),
    );
    // Zapisz mebel z nową ceną.
    if (updated != null && mounted) _replaceFurniture(updated);
  }

  // Panel z sumą cen.
  void _showPrices() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            // Suma i liczba mebli bez ceny.
            ListTile(
              title: const Text('Suma cen mebli'),
              subtitle: Text('Bez wyceny: ${_project.missing}'),
              trailing: Text(
                formatPln(_project.total),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const Divider(),
            // Lista mebli z cenami.
            for (final item in _project.furniture)
              ListTile(
                title: Text(furnitureLabel(item.kind)),
                subtitle: Text(
                  item.product ?? 'Wybierz mebel na planie, aby przypisać cenę',
                ),
                trailing: Text(
                  // Kreska = brak ceny.
                  item.price == null ? '—' : formatPln(item.price!),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // Podmień jeden mebel, resztę zostaw.
  void _replaceFurniture(Furniture item) => _commit(
    _project.copyWith(
      furniture: [
        for (final f in _project.furniture)
          if (f.id == item.id) item else f,
      ],
    ),
  );
  // Dodaj mebel z katalogu.
  Future<void> _addFurniture() async {
    // Pokaż katalog i czekaj na wybór.
    final item = await showModalBottomSheet<CatalogItem>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const FurnitureCatalogSheet(),
    );
    if (item == null || !mounted) return;

    // Utwórz mebel.
    final furniture = item.makeFurniture(0, 0);
    // Szukaj miejsca. Nie ma? Spróbuj obrócić o 90°.
    final fitted =
        findFreeSpot(_project, furniture) ??
        findFreeSpot(_project, furniture.copyWith(rotation: math.pi / 2));
    // Nie mieści się: powiedz dlaczego.
    if (fitted == null) {
      final reason = furniture.height > _project.height
          ? '${item.label} jest za wysoki do tego pokoju.'
          : 'Brak wolnego miejsca na mebel „${item.label}”.';
      showError(context, reason);
      return;
    }
    // Dodaj mebel i zaznacz go.
    _commit(_project.copyWith(furniture: [..._project.furniture, fitted]));
    setState(() => _selectedId = fitted.id);
  }

  // Obróć mebel o 90°.
  void _rotateFurniture() {
    final f = _selected;
    if (f == null) return;
    // Dodaj ćwierć obrotu.
    final turned = f.copyWith(
      rotation: (f.rotation + math.pi / 2) % (2 * math.pi),
    );
    // Jeśli po obrocie wystaje za ścianę, dosuń go do środka.
    final halfWidth = turned.bounds.width / 2;
    final halfDepth = turned.bounds.height / 2;
    final next = turned.copyWith(
      x: math.max(halfWidth, math.min(f.x, _project.width - halfWidth)),
      y: math.max(halfDepth, math.min(f.y, _project.depth - halfDepth)),
    );
    // Koliduje? Nie obracaj.
    if (!isValidPlacement(_project, next)) {
      showError(context, 'Obrót powoduje kolizję lub wyjście poza pokój.');
      return;
    }
    _replaceFurniture(next);
  }

  // Zmień wymiary pokoju.
  Future<void> _changeDimensions() async {
    // Okienko z trzema polami.
    final values = await numberDialog(
      context,
      'Wymiary pokoju (m)',
      ['Szerokość', 'Długość', 'Wysokość'],
      [_project.width, _project.depth, _project.height],
    );
    if (values == null || !mounted) return;
    // Pokój z nowymi wymiarami.
    final next = _project.copyWith(
      width: values[0],
      depth: values[1],
      height: values[2],
    );
    // Meble się nie mieszczą? Nie zmieniaj.
    if (next.furniture.any((item) => !isValidPlacement(next, item))) {
      showError(context, 'Meble nie mieszczą się w nowych wymiarach.');
      return;
    }
    _commit(next);
  }

  // Usuń zaznaczony mebel.
  void _removeFurniture() {
    final item = _selected;
    if (item == null) return;
    _commit(
      // Zostaw wszystkie oprócz usuwanego.
      _project.copyWith(
        furniture: _project.furniture
            .where((other) => other.id != item.id)
            .toList(),
      ),
    );
    setState(() => _selectedId = null);
  }

  // Złóż części ekranu.
  Widget _buildBody() => EditorLayout(
    // Pokaż plan 2D albo widok 3D.
    viewport: _view == _EditorView.plan
        ? PlanCanvas(
            project: _project,
            selectedId: _selectedId,
            onSelected: (id) => setState(() => _selectedId = id),
            onMove: _replaceFurniture,
          )
        // Nowy klucz = po zmianie pokoju wczytaj 3D od nowa.
        : RoomPreview3D(key: ObjectKey(_project), project: _project),
    // Przełącznik 2D / 3D.
    viewSwitcher: SegmentedButton<_EditorView>(
      segments: const [
        ButtonSegment(value: _EditorView.plan, label: Text('Plan 2D')),
        ButtonSegment(value: _EditorView.preview, label: Text('Widok 3D')),
      ],
      selected: {_view},
      showSelectedIcon: false,
      onSelectionChanged: (selection) =>
          setState(() => _view = selection.single),
    ),
    // Nazwa mebla, tylko na planie 2D.
    selectionLabel: _view == _EditorView.plan && _selected != null
        ? furnitureLabel(_selected!.kind)
        : null,
    // Przyciski: cena, obrót, usuń.
    furnitureActions: [
      IconButton(
        tooltip: 'Oferty i cena mebla',
        onPressed: _showOffers,
        icon: const Icon(Icons.shopping_bag_outlined),
      ),
      IconButton(
        tooltip: 'Obróć',
        onPressed: _rotateFurniture,
        icon: const Icon(Icons.rotate_right),
      ),
      IconButton(
        tooltip: 'Usuń',
        onPressed: _removeFurniture,
        icon: const Icon(Icons.delete_outline),
      ),
    ],
    // Wymiary pokoju.
    roomButton: OutlinedButton.icon(
      onPressed: _changeDimensions,
      icon: const Icon(Icons.architecture),
      label: const Text('Pokój'),
    ),
    // Dodawanie mebli.
    furnitureButton: FilledButton.icon(
      onPressed: _addFurniture,
      icon: const Icon(Icons.add),
      label: const Text('Meble'),
    ),
  );

  // Cały ekran z górnym paskiem.
  @override
  Widget build(BuildContext context) => PopScope(
    // Przycisk wstecz najpierw zapisuje.
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _leave();
    },
    child: Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: _leave,
          icon: const Icon(Icons.arrow_back),
        ),
        title: Text(
          _project.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        // Cofnij, ponów, suma cen, zapisz.
        actions: [
          IconButton(
            tooltip: 'Cofnij',
            onPressed: _history.canUndo && !_leaving ? _undo : null,
            icon: const Icon(Icons.undo),
          ),
          IconButton(
            tooltip: 'Ponów',
            onPressed: _history.canRedo && !_leaving ? _redo : null,
            icon: const Icon(Icons.redo),
          ),
          IconButton(
            tooltip: 'Suma cen mebli',
            onPressed: _showPrices,
            icon: const Icon(Icons.receipt_long_outlined),
          ),
          IconButton(
            tooltip: 'Zapisz',
            onPressed: _pendingSaves > 0 ? null : _save,
            icon: const Icon(Icons.save_outlined),
          ),
        ],
      ),
      // Przy wychodzeniu zablokuj dotyk.
      body: AbsorbPointer(absorbing: _leaving, child: _buildBody()),
    ),
  );
}
