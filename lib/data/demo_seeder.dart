import 'package:sqflite/sqflite.dart';
import 'db_helper.dart';

class DemoSeeder {
  /// Remplit la base au premier lancement (si elle est vide).
  static Future<void> seedIfEmpty() async {
    final db = await DbHelper.instance.database;
    final count = Sqflite.firstIntValue(
        await db.rawQuery('SELECT COUNT(*) FROM bus_lines')) ?? 0;
    if (count > 0) return;

    // nom de l'arrêt, minutes depuis l'arrêt précédent
    const lignes = <String, List<List<dynamic>>>{
      'Ligne 1 : Gare — Centre-Ville — EST Nador': [
        ['Gare Nador Ville', 0], ['Centre-Ville', 5], ['Bd Mohammed V', 6],
        ['Hôpital Hassani', 8], ['EST Nador', 4],
      ],
      'Ligne 2 : Selouane — Centre-Ville — FPN': [
        ['Selouane Centre', 0], ['Bouarg', 7], ['Ihaddaden', 5],
        ['Centre-Ville', 6], ['FPN Nador', 5], ['Cité Universitaire', 3],
      ],
      'Ligne 3 : Beni Ensar — Corniche — FPN': [
        ['Beni Ensar', 0], ['Port de Nador', 6], ['Corniche Marchica', 5],
        ['Lâari Cheikh', 4], ['FPN Nador', 6],
      ],
      'Ligne 4 : Cité Universitaire — EST Nador': [
        ['Cité Universitaire', 0], ['Hay Al Matar', 4], ['Centre-Ville', 6],
        ['Hôpital Hassani', 5], ['Ouled Mimoun', 4], ['EST Nador', 5],
      ],
    };

    await db.transaction((txn) async {
      final lineIds = <int>[];
      final stopIds = <List<int>>[];
      for (final ligne in lignes.entries) {
        final lineId = await txn.insert('bus_lines', {'name': ligne.key});
        final ids = <int>[];
        var ordre = 1;
        for (final arret in ligne.value) {
          ids.add(await txn.insert('bus_stops', {
            'line_id': lineId,
            'name': arret[0] as String,
            'stop_order': ordre++,
            'mins_from_prev': arret[1] as int,
          }));
        }
        lineIds.add(lineId);
        stopIds.add(ids);
      }

      // 2 signalements de démo
      final now = DateTime.now();
      await txn.insert('reports', {
        'line_id': lineIds[0], 'stop_id': stopIds[0][1],
        'status': 'PASSAGE', 'crowd_level': 2,
        'created_at': now.subtract(const Duration(minutes: 3)).toIso8601String(),
      });
      await txn.insert('reports', {
        'line_id': lineIds[1], 'stop_id': stopIds[1][2],
        'status': 'RETARD', 'crowd_level': 3,
        'created_at': now.subtract(const Duration(minutes: 10)).toIso8601String(),
      });
    });
  }
}