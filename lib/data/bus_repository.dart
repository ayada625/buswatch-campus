import 'package:sqflite/sqflite.dart';

import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../models/report.dart';
import 'db_helper.dart';

/// Point d'accès unique aux données pour les écrans.
class BusRepository {
  Future<List<BusLine>> getAllLines() async {
    final db = await DbHelper.instance.database;
    final rows = await db.query('bus_lines', orderBy: 'id');
    return rows.map(BusLine.fromMap).toList();
  }

  /// Recherche par nom de ligne OU par nom d'arrêt.
  Future<List<BusLine>> searchLines(String query) async {
    if (query.trim().isEmpty) return getAllLines();
    final db = await DbHelper.instance.database;
    final q = '%${query.trim()}%';
    final rows = await db.rawQuery('''
      SELECT DISTINCT l.id, l.name
      FROM bus_lines l
      LEFT JOIN bus_stops s ON s.line_id = l.id
      WHERE l.name LIKE ? OR s.name LIKE ?
      ORDER BY l.id
    ''', [q, q]);
    return rows.map(BusLine.fromMap).toList();
  }

  /// Arrêts d'une ligne, dans l'ordre du trajet.
  Future<List<BusStop>> getStopsByLine(int lineId) async {
    final db = await DbHelper.instance.database;
    final rows = await db.query('bus_stops',
        where: 'line_id = ?', whereArgs: [lineId], orderBy: 'stop_order');
    return rows.map(BusStop.fromMap).toList();
  }

  /// Derniers signalements, le plus récent d'abord.
  Future<List<Report>> getLatestReports({int limit = 5}) async {
    final db = await DbHelper.instance.database;
    final rows = await db.query('reports',
        orderBy: 'created_at DESC', limit: limit);
    return rows.map(Report.fromMap).toList();
  }

  /// Dernier signalement d'une ligne (pour l'ETA et l'anti-spam).
  Future<Report?> getLastReportForLine(int lineId) async {
    final db = await DbHelper.instance.database;
    final rows = await db.query('reports',
        where: 'line_id = ?', whereArgs: [lineId],
        orderBy: 'created_at DESC', limit: 1);
    return rows.isEmpty ? null : Report.fromMap(rows.first);
  }

  /// Identifiants des lignes marquées comme favorites.
  Future<Set<int>> getFavoriteLineIds() async {
    final db = await DbHelper.instance.database;
    final rows = await db.query('favorites');
    return {for (final row in rows) row['line_id'] as int};
  }

  /// Ajoute ou retire une ligne des favoris.
  Future<void> setFavorite(int lineId, bool favorite) async {
    final db = await DbHelper.instance.database;
    if (favorite) {
      await db.insert('favorites', {'line_id': lineId},
          conflictAlgorithm: ConflictAlgorithm.ignore);
    } else {
      await db.delete('favorites', where: 'line_id = ?', whereArgs: [lineId]);
    }
  }

  /// Nombre de signalements par état (`PASSAGE`, `RETARD`…).
  Future<Map<String, int>> getStatusCounts() async {
    final db = await DbHelper.instance.database;
    final rows = await db.rawQuery(
        'SELECT UPPER(status) AS status, COUNT(*) AS total '
        'FROM reports GROUP BY UPPER(status)');
    return {
      for (final row in rows) row['status'] as String: row['total'] as int,
    };
  }

  /// Enregistre un nouveau signalement et renvoie son id.
  Future<int> insertReport(Report report) async {
    final db = await DbHelper.instance.database;
    final data = report.toMap()..remove('id');
    return db.insert('reports', data);
  }
}