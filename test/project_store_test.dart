// Testy bazy danych.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:room_planer/model/room_project.dart';
import 'package:room_planer/storage/project_store.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  // Baza działająca na komputerze.
  sqfliteFfiInit();
  late Directory dir;
  late String databasePath;

  // Otwórz bazę w folderze testowym.
  ProjectStore openStore() => ProjectStore(
    directoryProvider: () async => dir,
    databaseFactory: databaseFactoryFfi,
  );

  // Przed testem: nowy pusty folder.
  setUp(() async {
    dir = await Directory.systemTemp.createTemp('room-store-');
    final prefix = '${dir.path}${Platform.pathSeparator}';
    databasePath = '${prefix}projects.sqlite3';
  });

  // Po teście: posprzątaj.
  tearDown(() async {
    await databaseFactoryFfi.deleteDatabase(databasePath);
    await dir.delete(recursive: true);
  });

  // Zapis zachowuje meble, ceny i kolejność.
  test(
    'SQLite preserves furniture, prices and order through queued autosaves',
    () async {
      final store = openStore();
      // Dwa obiekty, ta sama baza.
      final sameDatabase = openStore();
      final first = RoomProject(id: 'first', name: 'First');
      final room = RoomProject(
        id: 'new',
        name: 'Test',
        furniture: const [
          Furniture(
            id: 'chair',
            kind: 'chair',
            x: 1,
            y: 1,
            width: .5,
            depth: .5,
            height: 1,
            price: 12345,
          ),
        ],
      );
      // Trzy zapisy naraz.
      await Future.wait([
        store.save(first),
        sameDatabase.save(room),
        store.save(first.copyWith(name: 'Final')),
      ]);
      // Wczytaj i porównaj.
      final saved = await sameDatabase.load();
      expect(saved.map((project) => project.id), ['first', 'new']);
      // Wygrywa ostatni zapis.
      expect(saved.first.name, 'Final');
      expect(saved.last.floorArea, 16);
      expect(saved.last.total, 12345);
      expect(saved.last.toJson(), room.toJson());
    },
  );

  // Usunięty pokój nie wraca.
  test('a deleted room stays deleted after reopening the database', () async {
    final store = openStore();
    await store.save(RoomProject(id: 'removed', name: 'Removed'));
    await store.save(RoomProject(id: 'kept', name: 'Kept'));
    // Usuń jeden z dwóch.
    await store.delete('removed');

    // Zamknij bazę i otwórz ją od nowa.
    final connection = await databaseFactoryFfi.openDatabase(databasePath);
    await connection.close();
    expect((await openStore().load()).single.id, 'kept');
  });
}
