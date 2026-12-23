import 'package:sqflite/sqflite.dart';
import '../core/database/db_helper.dart';
import '../core/database/tables/activity_log_table.dart';
import '../models/activity_log_model.dart';

class ActivityLogRepository {
  final DbHelper _dbHelper;

  ActivityLogRepository({DbHelper? dbHelper})
      : _dbHelper = dbHelper ?? DbHelper.instance;

  Future<int> insert(ActivityLogModel log) async {
    final Database db = await _dbHelper.database;
    return db.insert(
      ActivityLogTable.tableName,
      log.toMap(includeId: false),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<List<ActivityLogModel>> getByUserId(int userId) async {
    final Database db = await _dbHelper.database;
    final rows = await db.query(
      ActivityLogTable.tableName,
      where: '${ActivityLogTable.colUserId} = ?',
      whereArgs: [userId],
      orderBy: '${ActivityLogTable.colId} DESC',
    );
    return rows.map(ActivityLogModel.fromMap).toList();
  }

  Future<List<ActivityLogModel>> getAll({int limit = 100}) async {
    final Database db = await _dbHelper.database;
    final rows = await db.query(
      ActivityLogTable.tableName,
      orderBy: '${ActivityLogTable.colId} DESC',
      limit: limit,
    );
    return rows.map(ActivityLogModel.fromMap).toList();
  }

  Future<int> delete(int id) async {
    final Database db = await _dbHelper.database;
    return db.delete(
      ActivityLogTable.tableName,
      where: '${ActivityLogTable.colId} = ?',
      whereArgs: [id],
    );
  }

  Future<int> clearByUserId(int userId) async {
    final Database db = await _dbHelper.database;
    return db.delete(
      ActivityLogTable.tableName,
      where: '${ActivityLogTable.colUserId} = ?',
      whereArgs: [userId],
    );
  }
}
