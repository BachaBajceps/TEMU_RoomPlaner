// Baza danych w telefonie (SQLite). Działa bez internetu.

import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart' as sqlite;

import 'package:synchronized/synchronized.dart';

import '../model/room_project.dart';

// Jeden pokój = jeden wiersz w tabeli.
class ProjectStore {
  ProjectStore({
    Future<Directory> Function()? directoryProvider,
    this.databaseFactory,
  }) : _directoryProvider =
           // Folder aplikacji w telefonie. W testach inny.
           directoryProvider ?? getApplicationDocumentsDirectory;

  // Nazwa tabeli.
  static const _table = 'projects';
  // Kolejka: jedna operacja naraz.
  static final _writes = Lock();
  // Gdzie leży plik bazy.
  final Future<Directory> Function() _directoryProvider;
  // Inna baza na potrzeby testów.
  final sqlite.DatabaseFactory? databaseFactory;
  // Otwarte połączenie z bazą.
  Future<sqlite.Database>? _connection;

  // Otwórz plik bazy.
  Future<sqlite.Database> _open() async {
    final directory = await _directoryProvider();
    final prefix = '${directory.path}${Platform.pathSeparator}';
    return (databaseFactory ?? sqlite.databaseFactory).openDatabase(
      '${prefix}projects.sqlite3',
      options: sqlite.OpenDatabaseOptions(
        version: 1,
        // Pierwsze uruchomienie: utwórz tabelę.
        onCreate: (db, _) => db.execute('''
          CREATE TABLE $_table (
            position INTEGER PRIMARY KEY,
            id TEXT NOT NULL UNIQUE,
            snapshot TEXT NOT NULL
          )
        '''),
      ),
    );
  }

  // Daj połączenie. Otwórz tylko raz.
  Future<sqlite.Database> _database() async {
    try {
      return await (_connection ??= _open());
    } catch (_) {
      // Błąd: następnym razem spróbuj od nowa.
      _connection = null;
      rethrow;
    }
  }

  // Pokój na wiersz tabeli. Dane trzymamy jako JSON.
  static Map<String, Object> _row(RoomProject project) => {
    'id': project.id,
    'snapshot': jsonEncode(project.toJson()),
  };

  // Wczytaj wszystkie pokoje.
  Future<List<RoomProject>> load() => _writes.synchronized(() async {
    final db = await _database();
    // Odczytaj wiersze po kolei.
    final rows = await db.query(
      _table,
      columns: ['snapshot'],
      orderBy: 'position',
    );
    return [
      // Każdy wiersz zamień na pokój.
      for (final row in rows)
        RoomProject.fromJson(
          jsonDecode(row['snapshot']! as String) as Map<String, dynamic>,
        ),
    ];
  });

  // Zapisz pokój.
  Future<void> save(RoomProject project) => _writes.synchronized(() async {
    final db = await _database();
    final row = _row(project);
    // Transakcja: zapisze się wszystko albo nic.
    await db.transaction((transaction) async {
      // Spróbuj poprawić istniejący wiersz.
      final updated = await transaction.update(
        _table,
        row,
        where: 'id = ?',
        whereArgs: [project.id],
      );
      // Nie było go? Dodaj nowy.
      if (updated == 0) await transaction.insert(_table, row);
    });
  });

  // Usuń pokój o tym numerze.
  Future<void> delete(String id) => _writes.synchronized(() async {
    final db = await _database();
    await db.delete(_table, where: 'id = ?', whereArgs: [id]);
  });
}
