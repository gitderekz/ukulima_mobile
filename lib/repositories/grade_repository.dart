// lib/repositories/grade_repository.dart
import 'package:ukulima_mobile_v1/models/grade.dart';

import '../core/database/app_database.dart';
import '../models/bale.dart';

class GradeRepository {
  final AppDatabase _database = AppDatabase();

  // Future<List<Grade>> searchGrades(String query, {int? cropId}) async {
  //   final db = await _database.database;
  //
  //   final result = await db.rawQuery('''
  //     SELECT * FROM grades
  //     WHERE name LIKE ?
  //     ${cropId != null ? 'AND cropId = ?' : ''}
  //     LIMIT 20
  //   ''', cropId != null
  //       ? ['%$query%', cropId]
  //       : ['%$query%']);
  //
  //   return result.map((e) => Grade.fromJson(e)).toList();
  // }
  Future<List<Grade>> searchGrades(String query, {int? cropId}) async {
    final db = await _database.database;

    final result = await db.rawQuery('''
    SELECT DISTINCT g.*
    FROM grades g
    INNER JOIN crop_grade_prices cgp ON g.id = cgp.gradeId
    WHERE g.name LIKE ?
    ${cropId != null ? 'AND cgp.cropId = ?' : ''}
    ORDER BY g.name ASC
    LIMIT 20
  ''', cropId != null
        ? ['%$query%', cropId]
        : ['%$query%']);

    return result.map((e) => Grade.fromJson(e)).toList();
  }

  Future<List<Grade>> getGrades() async {
    final db = await _database.database;

    final result = await db.query('grades', orderBy: 'name ASC');
    return result.map((json) => Grade.fromJson(json)).toList();
  }

  Future<Grade?> getGradeById(int id) async {
    final db = await _database.database;

    final result = await db.query(
      'grades',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isNotEmpty) {
      return Grade.fromJson(result.first);
    }
    return null;
  }
}