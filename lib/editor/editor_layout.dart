// Układ ekranu edytora: pion i poziom.

import 'dart:math' as math;

import 'package:flutter/material.dart';

// Ustawia gotowe części na ekranie.
class EditorLayout extends StatelessWidget {
  const EditorLayout({
    super.key,
    required this.viewport,
    required this.viewSwitcher,
    required this.roomButton,
    required this.furnitureButton,
    required this.selectionLabel,
    required this.furnitureActions,
  });

  // Plan 2D albo widok 3D.
  final Widget viewport;
  // Przełącznik 2D / 3D.
  final Widget viewSwitcher;
  // Przyciski na dole.
  final Widget roomButton;
  final Widget furnitureButton;
  // Nazwa zaznaczonego mebla. Null = nic.
  final String? selectionLabel;
  // Przyciski dla zaznaczonego mebla.
  final List<Widget> furnitureActions;

  // Nazwa mebla i jego przyciski.
  Widget _selectedActions(String kind, {required bool compact}) => Wrap(
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      if (!compact)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(kind),
        ),
      ...furnitureActions,
    ],
  );

  // Pasek z boku, gdy telefon jest poziomo.
  Widget _sidebar(double width) => SizedBox(
    width: width,
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(8, 4, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          viewSwitcher,
          // Mebel zaznaczony? Pokaż jego przyciski.
          if (selectionLabel case final kind?) ...[
            const SizedBox(height: 8),
            Text(kind, maxLines: 1, overflow: TextOverflow.ellipsis),
            _selectedActions(kind, compact: true),
          ],
          const SizedBox(height: 8),
          roomButton,
          const SizedBox(height: 8),
          furnitureButton,
        ],
      ),
    ),
  );

  // Dwa przyciski na dole, gdy telefon jest pionowo.
  Widget _footer() => Padding(
    padding: const EdgeInsets.all(12),
    child: Row(
      children: [
        Expanded(child: roomButton),
        const SizedBox(width: 8),
        Expanded(child: furnitureButton),
      ],
    ),
  );

  // Wybierz układ do rozmiaru ekranu.
  @override
  Widget build(BuildContext context) => SafeArea(
    child: LayoutBuilder(
      builder: (context, constraints) {
        // Czy to telefon w poziomie?
        final compact =
            constraints.maxWidth > constraints.maxHeight &&
            constraints.maxHeight < 500;
        final selectedKind = selectionLabel;

        // Widok jest zawsze w tym samym miejscu, więc obrót go nie resetuje.
        return Column(
          children: [
            // Pion: przełącznik na górze.
            compact
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.all(12),
                    child: SizedBox(
                      width: double.infinity,
                      child: viewSwitcher,
                    ),
                  ),
            // Środek ekranu.
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding: compact
                          ? const EdgeInsets.fromLTRB(12, 4, 4, 12)
                          : const EdgeInsets.symmetric(horizontal: 12),
                      // Plan lub 3D z zaokrąglonymi rogami.
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: ColoredBox(color: Colors.white, child: viewport),
                      ),
                    ),
                  ),
                  // Poziom: przyciski z boku.
                  if (compact)
                    _sidebar(math.min(238, constraints.maxWidth * .34)),
                ],
              ),
            ),
            // Pion: przyciski zaznaczonego mebla.
            if (!compact && selectedKind != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                child: _selectedActions(selectedKind, compact: false),
              ),
            // Pion: dolne przyciski.
            if (!compact) _footer(),
          ],
        );
      },
    ),
  );
}
