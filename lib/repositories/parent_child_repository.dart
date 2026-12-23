import 'package:sqflite/sqflite.dart';
import '../core/database/db_helper.dart';
import '../core/database/tables/parent_child_table.dart';
import '../models/parent_child_model.dart';

class ParentChildRepository {
  final DbHelper _dbHelper;

  ParentChildRepository({DbHelper? dbHelper})
      : _dbHelper = dbHelper ?? DbHelper.instance;

  Future<int> insert(ParentChildModel link) async {
    final Database db = await _dbHelper.database;
    return db.insert(
      ParentChildTable.tableName,
      link.toMap(includeId: false),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<List<ParentChildModel>> getChildrenLinks(int parentId) async {
    final Database db = await _dbHelper.database;
    final rows = await db.query(
      ParentChildTable.tableName,
      where: '${ParentChildTable.colParentId} = ?',
      whereArgs: [parentId],
    );
    return rows.map(ParentChildModel.fromMap).toList();
  }

  Future<List<ParentChildModel>> getParentLinks(int childId) async {
    final Database db = await _dbHelper.database;
    final rows = await db.query(
      ParentChildTable.tableName,
      where: '${ParentChildTable.colChildId} = ?',
      whereArgs: [childId],
    );
    return rows.map(ParentChildModel.fromMap).toList();
  }

  Future<List<ParentChildModel>> getAll() async {
    final Database db = await _dbHelper.database;
    final rows = await db.query(ParentChildTable.tableName);
    return rows.map(ParentChildModel.fromMap).toList();
  }

  Future<int> update(ParentChildModel link) async {
    if (link.id == null) return 0;
    final Database db = await _dbHelper.database;
    return db.update(
      ParentChildTable.tableName,
      link.toMap(includeId: false),
      where: '${ParentChildTable.colId} = ?',
      whereArgs: [link.id],
    );
  }

  Future<int> delete(int id) async {
    final Database db = await _dbHelper.database;
    return db.delete(
      ParentChildTable.tableName,
      where: '${ParentChildTable.colId} = ?',
      whereArgs: [id],
    );
  }
}
