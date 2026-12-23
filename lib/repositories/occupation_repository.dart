import 'package:sqflite/sqflite.dart';
import '../core/database/db_helper.dart';
import '../core/database/tables/occupation_table.dart';
import '../models/occupation_model.dart';

class OccupationRepository {
  final DbHelper _dbHelper;

  OccupationRepository({DbHelper? dbHelper})
      : _dbHelper = dbHelper ?? DbHelper.instance;

  Future<int> insert(OccupationModel occupation) async {
    final Database db = await _dbHelper.database;
    return db.insert(
      OccupationTable.tableName,
      occupation.toMap(includeId: false),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<List<OccupationModel>> getByPersonId(int personId) async {
    final Database db = await _dbHelper.database;
    final rows = await db.query(
      OccupationTable.tableName,
      where: '${OccupationTable.colPersonId} = ?',
      whereArgs: [personId],
      orderBy: '${OccupationTable.colStartDate} DESC',
    );
    return rows.map(OccupationModel.fromMap).toList();
  }

  Future<int> update(OccupationModel occupation) async {
    if (occupation.id == null) return 0;
    final Database db = await _dbHelper.database;
    return db.update(
      OccupationTable.tableName,
      occupation.toMap(includeId: false),
      where: '${OccupationTable.colId} = ?',
      whereArgs: [occupation.id],
    );
  }

  Future<int> delete(int id) async {
    final Database db = await _dbHelper.database;
    return db.delete(
      OccupationTable.tableName,
      where: '${OccupationTable.colId} = ?',
      whereArgs: [id],
    );
  }
}
