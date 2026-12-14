import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DbHelper {
  DbHelper._();
  static final DbHelper instance = DbHelper._();
  static Database? _db;

  Future<Database> get database async {
    _db ??= await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'buswatch.db');
    return openDatabase(
      path,
      version: 2,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE bus_lines(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL
          )''');
        await db.execute('''
          CREATE TABLE bus_stops(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            line_id INTEGER NOT NULL,
            name TEXT NOT NULL,
            stop_order INTEGER NOT NULL,
            mins_from_prev INTEGER NOT NULL,
            FOREIGN KEY (line_id) REFERENCES bus_lines(id)
          )''');
        await db.execute('''
          CREATE TABLE reports(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            line_id INTEGER NOT NULL,
            stop_id INTEGER NOT NULL,
            status TEXT NOT NULL,
            crowd_level INTEGER NOT NULL,
            created_at TEXT NOT NULL,
            FOREIGN KEY (line_id) REFERENCES bus_lines(id),
            FOREIGN KEY (stop_id) REFERENCES bus_stops(id)
          )''');
        await _createFavorites(db);
      },
      // Base déjà installée en version 1 : on ajoute seulement la table des
      // favoris, sans toucher aux signalements existants.
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) await _createFavorites(db);
      },
    );
  }

  static Future<void> _createFavorites(Database db) => db.execute('''
        CREATE TABLE favorites(
          line_id INTEGER PRIMARY KEY,
          FOREIGN KEY (line_id) REFERENCES bus_lines(id)
        )''');
}