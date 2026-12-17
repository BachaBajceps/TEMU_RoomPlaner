// Pierwszy ekran: lista pokoi.

import 'package:flutter/material.dart';

import '../account/account_page.dart';
import '../account/account_session.dart';
import '../editor/editor_page.dart';
import '../model/room_project.dart';
import '../shared/project_dialogs.dart';
import 'projects_controller.dart';

// Ekran „Moje wnętrza”.
class ProjectsPage extends StatelessWidget {
  const ProjectsPage({
    super.key,
    required this.controller,
    required this.account,
  });

  // Lista pokoi.
  final ProjectsController controller;
  // Zalogowany użytkownik.
  final AccountSession account;

  // Otwórz pokój w edytorze.
  Future<void> _open(BuildContext context, RoomProject project) =>
      Navigator.push<void>(
        context,
        MaterialPageRoute(
          builder: (_) => EditorPage(project: project, onSave: controller.save),
        ),
      );

  // Utwórz nowy pokój.
  Future<void> _create(BuildContext context) async {
    // Zapytaj o nazwę.
    final name = await textDialog(
      context,
      'Nowy projekt',
      'Nazwa pokoju',
      'Mój pokój',
    );
    // Anulowano albo pusta nazwa.
    if (name == null || name.trim().isEmpty || !context.mounted) return;
    final project = RoomProject(id: newId(), name: name.trim());
    try {
      // Zapisz w bazie.
      await controller.save(project);
    } catch (_) {
      // Nie udało się zapisać.
      if (context.mounted) {
        showError(context, 'Nie udało się zapisać projektu.');
      }
      return;
    }
    // Od razu otwórz nowy pokój.
    if (context.mounted) await _open(context, project);
  }

  // Usuń pokój.
  Future<void> _delete(BuildContext context, RoomProject project) async {
    // Najpierw zapytaj, czy na pewno.
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Usunąć projekt?'),
        content: Text(
          'Projekt „${project.name}” zostanie usunięty z telefonu.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Anuluj'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Usuń'),
          ),
        ],
      ),
    );
    // Anulowano.
    if (confirm != true || !context.mounted) return;
    try {
      // Usuń z bazy.
      await controller.delete(project.id);
    } catch (_) {
      if (context.mounted) showError(context, 'Nie udało się usunąć projektu.');
    }
  }

  // Wygląd ekranu.
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    // Odśwież, gdy zmieni się lista lub konto.
    listenable: Listenable.merge([controller, account]),
    builder: (context, _) => Scaffold(
      appBar: AppBar(
        title: const Text('Moje wnętrza'),
        actions: [
          // Ikona konta. Pełna = zalogowany.
          IconButton(
            tooltip: 'Konto',
            icon: Icon(
              account.user == null
                  ? Icons.account_circle_outlined
                  : Icons.account_circle,
            ),
            onPressed: () => Navigator.of(context).push<void>(
              MaterialPageRoute(builder: (_) => AccountPage(session: account)),
            ),
          ),
        ],
      ),
      // Przycisk „Nowy projekt”.
      floatingActionButton: FloatingActionButton.extended(
        onPressed: controller.loading || controller.error != null
            ? null
            : () => _create(context),
        icon: const Icon(Icons.add),
        label: const Text('Nowy projekt'),
      ),
      // Ładowanie, błąd, pusto albo lista.
      body: controller.loading
          ? const Center(child: CircularProgressIndicator())
          : controller.error != null
          // Błąd odczytu i przycisk ponowienia.
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(controller.error!),
                    TextButton(
                      onPressed: controller.load,
                      child: const Text('Spróbuj ponownie'),
                    ),
                  ],
                ),
              ),
            )
          : controller.projects.isEmpty
          // Nie ma jeszcze żadnego pokoju.
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.meeting_room_outlined,
                    size: 72,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Zaprojektuj swoją przestrzeń',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  const Text('Utwórz pierwszy pokój, aby zacząć.'),
                ],
              ),
            )
          // Lista pokoi.
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              itemCount: controller.projects.length,
              itemBuilder: (context, i) {
                final p = controller.projects[i];
                return Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: CircleAvatar(child: Icon(Icons.home_outlined)),
                    title: Text(
                      p.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    // Powierzchnia i liczba mebli.
                    subtitle: Text(
                      '${p.floorArea.toStringAsFixed(1)} m² · ${p.furniture.length} szt.',
                    ),
                    // Dotknięcie otwiera pokój.
                    onTap: () => _open(context, p),
                    // Kosz usuwa pokój.
                    trailing: IconButton(
                      tooltip: 'Usuń',
                      onPressed: () => _delete(context, p),
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ),
                );
              },
            ),
    ),
  );
}
