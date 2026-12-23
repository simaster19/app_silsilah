import 'package:sqflite/sqflite.dart';
import '../core/database/db_helper.dart';
import '../core/database/tables/education_table.dart';
import '../models/education_model.dart';

class EducationRepository {
  final DbHelper _dbHelper;

  EducationRepository({DbHelper? dbHelper})
      : _dbHelper = dbHelper ?? DbHelper.instance;

  Future<int> insert(EducationModel education) async {
    final Database db = await _dbHelper.database;
    return db.insert(
      EducationTable.tableName,
      education.toMap(includeId: false),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<List<EducationModel>> getByPersonId(int personId) async {
    final Database db = await _dbHelper.database;
    final rows = await db.query(
      EducationTable.tableName,
      where: '${EducationTable.colPersonId} = ?',
      whereArgs: [personId],
      orderBy: '${EducationTable.colStartYear} DESC',
    );
    return rows.map(EducationModel.fromMap).toList();
  }

  Future<int> update(EducationModel education) async {
    if (education.id == null) return 0;
    final Database db = await _dbHelper.database;
    return db.update(
      EducationTable.tableName,
      education.toMap(includeId: false),
      where: '${EducationTable.colId} = ?',
      whereArgs: [education.id],
    );
  }

  Future<int> delete(int id) async {
    final Database db = await _dbHelper.database;
    return db.delete(
      EducationTable.tableName,
      where: '${EducationTable.colId} = ?',
      whereArgs: [id],
    );
  }
}
