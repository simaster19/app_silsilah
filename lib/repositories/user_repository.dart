import 'package:sqflite/sqflite.dart';
import '../core/database/db_helper.dart';
import '../core/database/tables/user_table.dart';
import '../models/user_model.dart';

class UserRepository {
  final DbHelper _dbHelper;

  UserRepository({DbHelper? dbHelper}) : _dbHelper = dbHelper ?? DbHelper.instance;

  Future<int> insert(UserModel user) async {
    final Database db = await _dbHelper.database;
    return db.insert(
      UserTable.tableName,
      user.toMap(includeId: false),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<UserModel?> getById(int id) async {
    final Database db = await _dbHelper.database;
    final rows = await db.query(
      UserTable.tableName,
      where: '${UserTable.colId} = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return UserModel.fromMap(rows.first);
  }

  Future<UserModel?> getByEmail(String email) async {
    final Database db = await _dbHelper.database;
    final rows = await db.query(
      UserTable.tableName,
      where: '${UserTable.colEmail} = ?',
      whereArgs: [email.trim().toLowerCase()],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return UserModel.fromMap(rows.first);
  }

  Future<UserModel?> getByGoogleId(String googleId) async {
    final Database db = await _dbHelper.database;
    final rows = await db.query(
      UserTable.tableName,
      where: '${UserTable.colGoogleId} = ?',
      whereArgs: [googleId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return UserModel.fromMap(rows.first);
  }

  Future<List<UserModel>> getAll() async {
    final Database db = await _dbHelper.database;
    final rows = await db.query(
      UserTable.tableName,
      orderBy: '${UserTable.colId} DESC',
    );
    return rows.map(UserModel.fromMap).toList();
  }

  Future<int> update(UserModel user) async {
    if (user.id == null) return 0;
    final Database db = await _dbHelper.database;
    return db.update(
      UserTable.tableName,
      user.toMap(includeId: false),
      where: '${UserTable.colId} = ?',
      whereArgs: [user.id],
    );
  }

  Future<int> delete(int id) async {
    final Database db = await _dbHelper.database;
    return db.delete(
      UserTable.tableName,
      where: '${UserTable.colId} = ?',
      whereArgs: [id],
    );
  }
}
