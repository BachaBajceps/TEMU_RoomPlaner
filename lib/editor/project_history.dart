// Historia zmian: cofnij i ponów.

import '../model/room_project.dart';

// Pamięta kolejne wersje pokoju.
class ProjectHistory {
  ProjectHistory(this._current);

  // Pokój, który teraz widać.
  RoomProject _current;
  RoomProject get current => _current;
  // Starsze wersje, do cofania.
  final List<RoomProject> _undo = [];
  // Cofnięte wersje, do ponowienia.
  final List<RoomProject> _redo = [];
  // Czy jest co cofnąć lub ponowić?
  bool get canUndo => _undo.isNotEmpty;
  bool get canRedo => _redo.isNotEmpty;
  // Zapisz nową zmianę.
  void commit(RoomProject next) {
    // Nic się nie zmieniło.
    if (identical(current, next)) return;
    // Odłóż obecną wersję.
    _undo.add(current);
    // Pamiętaj najwyżej 100 kroków.
    if (_undo.length > 100) _undo.removeAt(0);
    // Nowa wersja staje się obecną.
    _current = next;
    // Po nowej zmianie nie ma czego ponawiać.
    _redo.clear();
  }

  // Cofnij o jeden krok.
  RoomProject undo() {
    if (canUndo) {
      _redo.add(current);
      _current = _undo.removeLast();
    }
    return current;
  }

  // Ponów cofnięty krok.
  RoomProject redo() {
    if (canRedo) {
      _undo.add(current);
      _current = _redo.removeLast();
    }
    return current;
  }
}
