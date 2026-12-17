// Wspólne okienka i komunikaty.

import 'package:flutter/material.dart';

// Tekst na metry. Zły tekst = null.
double? _parseMeters(String input) {
  // Przecinek też działa.
  final value = double.tryParse(input.trim().replaceAll(',', '.'));
  // Dozwolone: więcej niż 0, najwyżej 100 m.
  return value != null && value > 0 && value <= 100 ? value : null;
}

// Krótki komunikat na dole ekranu.
void showError(BuildContext context, String message) =>
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));

// Trzyma pola tekstowe, aż okienko całkiem zniknie.
class _DialogControllers extends StatefulWidget {
  const _DialogControllers({
    required this.initialValues,
    required this.builder,
  });
  // Teksty na start.
  final List<String> initialValues;
  // Wygląd okienka.
  final Widget Function(BuildContext, List<TextEditingController>) builder;

  @override
  State<_DialogControllers> createState() => _DialogControllersState();
}

class _DialogControllersState extends State<_DialogControllers> {
  // Jeden kontroler na każde pole.
  late final controllers = [
    for (final value in widget.initialValues)
      TextEditingController(text: value),
  ];

  // Sprzątanie pól.
  @override
  void dispose() {
    for (final controller in controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, controllers);
}

// Okienko z jednym polem. Null = anulowano.
Future<String?> textDialog(
  BuildContext context,
  String title,
  String label,
  String initial,
) => showDialog<String>(
  context: context,
  builder: (c) => _DialogControllers(
    initialValues: [initial],
    builder: (c, controllers) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: controllers.single,
        autofocus: true,
        decoration: InputDecoration(labelText: label),
      ),
      actions: [
        TextButton(
          // Anuluj: nic nie oddawaj.
          onPressed: () => Navigator.pop(c),
          child: const Text('Anuluj'),
        ),
        FilledButton(
          // Zapisz: oddaj wpisany tekst.
          onPressed: () => Navigator.pop(c, controllers.single.text),
          child: const Text('Zapisz'),
        ),
      ],
    ),
  ),
);

// Okienko z kilkoma liczbami, np. wymiary.
Future<List<double>?> numberDialog(
  BuildContext context,
  String title,
  List<String> labels,
  List<double> values,
) => showDialog<List<double>>(
  context: context,
  builder: (c) => _DialogControllers(
    initialValues: values.map((value) => value.toString()).toList(),
    builder: (c, controllers) => AlertDialog(
      title: Text(title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Jedno pole na każdą liczbę.
            for (var i = 0; i < labels.length; i++)
              TextField(
                controller: controllers[i],
                // Klawiatura z cyframi.
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(labelText: labels[i]),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          // Anuluj.
          onPressed: () => Navigator.pop(c),
          child: const Text('Anuluj'),
        ),
        FilledButton(
          // Zapisz: sprawdź liczby.
          onPressed: () {
            final numbers = controllers
                .map((controller) => _parseMeters(controller.text))
                .toList();
            // Któraś jest zła: pokaż błąd.
            if (numbers.contains(null)) {
              showError(
                context,
                'Wymiary muszą być większe od zera i nie przekraczać 100 m.',
              );
              return;
            }
            // Wszystkie dobre: oddaj je.
            Navigator.pop(c, numbers.cast<double>());
          },
          child: const Text('Zapisz'),
        ),
      ],
    ),
  ),
);
