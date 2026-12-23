import 'package:sqflite/sqflite.dart';
import '../core/database/db_helper.dart';
import '../core/database/tables/family_table.dart';
import '../models/family_model.dart';

class FamilyRepository {
  final DbHelper _dbHelper;

  FamilyRepository({DbHelper? dbHelper})
      : _dbHelper = dbHelper ?? DbHelper.instance;

  Future<int> insert(FamilyModel family) async {
    final Database db = await _dbHelper.database;
    return db.insert(
      FamilyTable.tableName,
      family.toMap(includeId: false),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<FamilyModel?> getById(int id) async {
    final Database db = await _dbHelper.database;
    final rows = await db.query(
      FamilyTable.tableName,
      where: '${FamilyTable.colId} = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return FamilyModel.fromMap(rows.first);
  }

  Future<FamilyModel?> getByCode(String familyCode) async {
    final Database db = await _dbHelper.database;
    final rows = await db.query(
      FamilyTable.tableName,
      where: '${FamilyTable.colFamilyCode} = ?',
      whereArgs: [familyCode.trim()],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return FamilyModel.fromMap(rows.first);
  }

  Future<List<FamilyModel>> getByCreator(int userId) async {
    final Database db = await _dbHelper.database;
    final rows = await db.query(
      FamilyTable.tableName,
      where: '${FamilyTable.colCreatedBy} = ?',
      whereArgs: [userId],
      orderBy: '${FamilyTable.colId} DESC',
    );
    return rows.map(FamilyModel.fromMap).toList();
  }

  Future<List<FamilyModel>> getAll({bool onlyActive = false}) async {
    final Database db = await _dbHelper.database;
    final rows = await db.query(
      FamilyTable.tableName,
      where: onlyActive ? '${FamilyTable.colIsActive} = ?' : null,
      whereArgs: onlyActive ? [1] : null,
      orderBy: '${FamilyTable.colFamilyName} ASC',
    );
    return rows.map(FamilyModel.fromMap).toList();
  }

  Future<int> update(FamilyModel family) async {
    if (family.id == null) return 0;
    final Database db = await _dbHelper.database;
    return db.update(
      FamilyTable.tableName,
      family.toMap(includeId: false),
      where: '${FamilyTable.colId} = ?',
      whereArgs: [family.id],
    );
  }

  Future<int> delete(int id) async {
    final Database db = await _dbHelper.database;
    return db.delete(
      FamilyTable.tableName,
      where: '${FamilyTable.colId} = ?',
      whereArgs: [id],
    );
  }
}
