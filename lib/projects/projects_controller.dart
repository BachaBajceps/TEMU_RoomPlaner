// Globalny stan: lista wszystkich pokoi.

import 'package:flutter/foundation.dart';

import '../model/room_project.dart';
import '../storage/project_store.dart';

// Gdy lista się zmieni, ekrany same się odświeżą.
class ProjectsController extends ChangeNotifier {
  ProjectsController(this._store);

  // Baza danych.
  final ProjectStore _store;
  // Pokoje w pamięci.
  List<RoomProject> _projects = const [];
  // Czy trwa wczytywanie?
  bool _loading = true;
  // Czy obiekt jest już zamknięty?
  bool _disposed = false;
  // Komunikat o błędzie.
  String? _error;

  // Odczyt danych dla ekranów.
  List<RoomProject> get projects => _projects;
  bool get loading => _loading;
  String? get error => _error;

  // Wczytaj pokoje z bazy.
  Future<void> load() async {
    // Pokaż ładowanie.
    _loading = true;
    _error = null;
    _publish();
    try {
      // Odczytaj bazę.
      _projects = List.unmodifiable(await _store.load());
    } catch (_) {
      // Nie udało się odczytać.
      _error = 'Nie udało się odczytać zapisanych projektów.';
    } finally {
      // Ukryj ładowanie.
      _loading = false;
      _publish();
    }
  }

  // Zapisz pokój.
  Future<void> save(RoomProject project) async {
    // Najpierw do bazy.
    await _store.save(project);
    // Potem popraw listę w pamięci.
    final index = _projects.indexWhere((entry) => entry.id == project.id);
    final updated = [..._projects];
    if (index == -1) {
      // Nowy pokój: dodaj.
      updated.add(project);
    } else {
      // Stary pokój: podmień.
      updated[index] = project;
    }
    _projects = List.unmodifiable(updated);
    _publish();
  }

  // Usuń pokój z bazy i z listy.
  Future<void> delete(String id) async {
    await _store.delete(id);
    _projects = List.unmodifiable(
      _projects.where((project) => project.id != id),
    );
    _publish();
  }

  // Powiedz ekranom: odśwież się.
  void _publish() {
    if (!_disposed) notifyListeners();
  }

  // Sprzątanie.
  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
