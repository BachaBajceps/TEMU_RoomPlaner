// Plan 2D: pokój z góry i przesuwanie mebli.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../model/furniture_catalog.dart';
import '../model/room_project.dart';

// Rysunek pokoju.
class PlanCanvas extends StatefulWidget {
  const PlanCanvas({
    super.key,
    required this.project,
    required this.selectedId,
    required this.onSelected,
    required this.onMove,
  });
  // Pokój do narysowania.
  final RoomProject project;
  // Który mebel jest zaznaczony.
  final String? selectedId;
  // Daj znać: zaznaczono mebel.
  final ValueChanged<String?> onSelected;
  // Daj znać: przesunięto mebel.
  final ValueChanged<Furniture> onMove;

  @override
  State<PlanCanvas> createState() => _PlanCanvasState();
}

class _PlanCanvasState extends State<PlanCanvas> {
  // Mebel trzymany palcem.
  Furniture? _dragged;

  // Palec puszczony.
  void _drop() {
    final item = _dragged;
    // Koniec przeciągania.
    setState(() => _dragged = null);
    if (item == null) return;
    // Dobre miejsce: zapisz nową pozycję.
    if (isValidPlacement(widget.project, item)) {
      widget.onMove(item);
    } else {
      // Złe miejsce: mebel wraca, pokaż komunikat.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Mebel wychodzi poza pokój lub nachodzi na inny mebel.',
          ),
        ),
      );
    }
  }

  // Jeden mebel na planie.
  Widget _tile(Furniture item, double scale) {
    // Czy ten mebel jest teraz przesuwany?
    final moving = item.id == _dragged?.id;
    // Przesuwany rysuj tam, gdzie palec.
    final current = moving ? _dragged! : item;
    final selected = widget.selectedId == item.id;
    // Czy stoi w złym miejscu?
    final invalid = moving && !isValidPlacement(widget.project, current);
    // Prostokąt mebla w metrach.
    final rect = current.bounds;
    return Positioned(
      key: ValueKey(item.id),
      // Metry na piksele.
      left: rect.left * scale,
      top: rect.top * scale,
      width: rect.width * scale,
      height: rect.height * scale,
      child: GestureDetector(
        // Dotknięcie zaznacza.
        onTap: () => widget.onSelected(item.id),
        // Początek przesuwania.
        onPanStart: (_) {
          widget.onSelected(item.id);
          setState(() => _dragged = item);
        },
        // Palec się rusza.
        onPanUpdate: (details) {
          // Piksele na metry.
          final delta = details.delta / scale;
          final last = _dragged!;
          setState(
            // Przesuń mebel za palcem.
            () => _dragged = last.copyWith(
              x: last.x + delta.dx,
              y: last.y + delta.dy,
            ),
          );
        },
        // Przerwano gest: mebel wraca.
        onPanCancel: () => setState(() => _dragged = null),
        // Palec puszczony: sprawdź miejsce.
        onPanEnd: (_) => _drop(),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            // Złe miejsce = czerwony.
            color: invalid ? Colors.red.shade200 : Color(item.color),
            borderRadius: BorderRadius.circular(4),
            // Zaznaczony ma grubszą ramkę.
            border: Border.all(
              color: selected ? Colors.teal.shade900 : Colors.black38,
              width: selected ? 3 : 1,
            ),
          ),
          // Nazwa mebla, zmniejszona do jego rozmiaru.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Text(furnitureLabel(item.kind)),
            ),
          ),
        ),
      ),
    );
  }

  // Cały plan.
  @override
  Widget build(BuildContext context) {
    final room = widget.project;
    return Column(
      children: [
        const SizedBox(height: 12),
        // Wymiary i powierzchnia pokoju.
        Text(
          '${room.width} × ${room.depth} m · ${room.floorArea.toStringAsFixed(2)} m²',
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: LayoutBuilder(
              builder: (context, size) {
                // Ile pikseli ma 1 metr, żeby pokój się zmieścił.
                final scale = math.min(
                  size.maxWidth / room.width,
                  size.maxHeight / room.depth,
                );
                // Brak miejsca na ekranie.
                if (scale <= 0) return const SizedBox.shrink();
                return Center(
                  // Podłoga i ściany.
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xffe6dac8),
                      border: Border.all(
                        color: const Color(0xff364944),
                        width: 3,
                      ),
                    ),
                    child: SizedBox(
                      // Rozmiar pokoju w pikselach.
                      width: scale * room.width,
                      height: scale * room.depth,
                      child: Stack(
                        children: [
                          // Dotknięcie podłogi odznacza mebel.
                          Positioned.fill(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => widget.onSelected(null),
                            ),
                          ),
                          // Narysuj wszystkie meble.
                          for (final item in room.furniture) _tile(item, scale),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
