import 'package:sqflite/sqflite.dart';
import '../core/database/db_helper.dart';
import '../core/database/tables/marriage_table.dart';
import '../models/marriage_model.dart';

class MarriageRepository {
  final DbHelper _dbHelper;

  MarriageRepository({DbHelper? dbHelper})
      : _dbHelper = dbHelper ?? DbHelper.instance;

  Future<int> insert(MarriageModel marriage) async {
    final Database db = await _dbHelper.database;
    return db.insert(
      MarriageTable.tableName,
      marriage.toMap(includeId: false),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<MarriageModel?> getById(int id) async {
    final Database db = await _dbHelper.database;
    final rows = await db.query(
      MarriageTable.tableName,
      where: '${MarriageTable.colId} = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return MarriageModel.fromMap(rows.first);
  }

  Future<List<MarriageModel>> getByPersonId(int personId) async {
    final Database db = await _dbHelper.database;
    final rows = await db.query(
      MarriageTable.tableName,
      where: '${MarriageTable.colHusbandId} = ? OR ${MarriageTable.colWifeId} = ?',
      whereArgs: [personId, personId],
      orderBy: '${MarriageTable.colMarriageDate} ASC',
    );
    return rows.map(MarriageModel.fromMap).toList();
  }

  Future<List<MarriageModel>> getAll() async {
    final Database db = await _dbHelper.database;
    final rows = await db.query(
      MarriageTable.tableName,
      orderBy: '${MarriageTable.colId} DESC',
    );
    return rows.map(MarriageModel.fromMap).toList();
  }

  Future<int> update(MarriageModel marriage) async {
    if (marriage.id == null) return 0;
    final Database db = await _dbHelper.database;
    return db.update(
      MarriageTable.tableName,
      marriage.toMap(includeId: false),
      where: '${MarriageTable.colId} = ?',
      whereArgs: [marriage.id],
    );
  }

  Future<int> delete(int id) async {
    final Database db = await _dbHelper.database;
    return db.delete(
      MarriageTable.tableName,
      where: '${MarriageTable.colId} = ?',
      whereArgs: [id],
    );
  }
}
