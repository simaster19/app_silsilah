import 'package:sqflite/sqflite.dart';
import '../core/database/db_helper.dart';
import '../core/database/tables/person_table.dart';
import '../models/person_model.dart';

class PersonRepository {
  final DbHelper _dbHelper;

  PersonRepository({DbHelper? dbHelper})
      : _dbHelper = dbHelper ?? DbHelper.instance;

  Future<int> insert(PersonModel person) async {
    final Database db = await _dbHelper.database;
    return db.insert(
      PersonTable.tableName,
      person.toMap(includeId: false),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<PersonModel?> getById(int id) async {
    final Database db = await _dbHelper.database;
    final rows = await db.query(
      PersonTable.tableName,
      where: '${PersonTable.colId} = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return PersonModel.fromMap(rows.first);
  }

  Future<List<PersonModel>> getByFamilyId(int familyId) async {
    final Database db = await _dbHelper.database;
    final rows = await db.query(
      PersonTable.tableName,
      where: '${PersonTable.colFamilyId} = ?',
      whereArgs: [familyId],
      orderBy: '${PersonTable.colFullName} ASC',
    );
    return rows.map(PersonModel.fromMap).toList();
  }

  Future<List<PersonModel>> searchInFamily(int familyId, String query) async {
    final Database db = await _dbHelper.database;
    final pattern = '%${query.trim()}%';
    final rows = await db.query(
      PersonTable.tableName,
      where: '''
        ${PersonTable.colFamilyId} = ? AND (
          ${PersonTable.colFullName} LIKE ? OR
          ${PersonTable.colNickname} LIKE ? OR
          ${PersonTable.colNik} LIKE ?
        )
      ''',
      whereArgs: [familyId, pattern, pattern, pattern],
      orderBy: '${PersonTable.colFullName} ASC',
    );
    return rows.map(PersonModel.fromMap).toList();
  }

  Future<int> update(PersonModel person) async {
    if (person.id == null) return 0;
    final Database db = await _dbHelper.database;
    return db.update(
      PersonTable.tableName,
      person.toMap(includeId: false),
      where: '${PersonTable.colId} = ?',
      whereArgs: [person.id],
    );
  }

  Future<int> delete(int id) async {
    final Database db = await _dbHelper.database;
    return db.delete(
      PersonTable.tableName,
      where: '${PersonTable.colId} = ?',
      whereArgs: [id],
    );
  }
}
