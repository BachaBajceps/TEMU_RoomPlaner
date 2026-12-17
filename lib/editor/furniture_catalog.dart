// Wysuwana lista mebli do dodania.

import 'package:flutter/material.dart';

import '../model/furniture_catalog.dart';

// Panel z katalogiem.
class FurnitureCatalogSheet extends StatelessWidget {
  const FurnitureCatalogSheet({super.key});

  // Ikona do rodzaju mebla.
  IconData _icon(String kind) => switch (kind) {
    'bed' => Icons.bed_outlined,
    'desk' => Icons.desk_outlined,
    'wardrobe' => Icons.door_sliding_outlined,
    'chair' => Icons.chair_outlined,
    'sofa' => Icons.weekend_outlined,
    'table' => Icons.table_restaurant_outlined,
    'lamp' => Icons.light_outlined,
    _ => Icons.view_week_outlined,
  };

  // Wygląd panelu.
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Mała kreska u góry panelu.
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 18),
            // Tytuł.
            Text(
              'Katalog mebli',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 4),
            // Podpowiedź.
            Text(
              'Wybierz element, aby dodać go do pokoju.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            Flexible(
              // Lista mebli.
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: furnitureCatalog.length,
                itemBuilder: (context, index) {
                  final item = furnitureCatalog[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    // Ikona w kolorze mebla.
                    leading: CircleAvatar(
                      backgroundColor: Color(item.color)
                          .withValues(alpha: 0.25),
                      child: Icon(
                        _icon(item.kind),
                        color: const Color(0xff355b50),
                      ),
                    ),
                    // Nazwa i wymiary.
                    title: Text(item.label),
                    subtitle: Text(
                      '${item.width.toStringAsFixed(2)} × ${item.depth.toStringAsFixed(2)} × ${item.height.toStringAsFixed(2)} m',
                    ),
                    trailing: const Icon(Icons.add_circle_outline),
                    // Zamknij panel i oddaj wybrany mebel.
                    onTap: () => Navigator.pop(context, item),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
