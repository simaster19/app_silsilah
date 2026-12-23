import 'package:sqflite/sqflite.dart';
import '../core/database/db_helper.dart';
import '../core/database/tables/photo_table.dart';
import '../models/photo_model.dart';

class PhotoRepository {
  final DbHelper _dbHelper;

  PhotoRepository({DbHelper? dbHelper})
      : _dbHelper = dbHelper ?? DbHelper.instance;

  Future<int> insert(PhotoModel photo) async {
    final Database db = await _dbHelper.database;
    return db.insert(
      PhotoTable.tableName,
      photo.toMap(includeId: false),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<List<PhotoModel>> getByPersonId(int personId) async {
    final Database db = await _dbHelper.database;
    final rows = await db.query(
      PhotoTable.tableName,
      where: '${PhotoTable.colPersonId} = ?',
      whereArgs: [personId],
      orderBy: '${PhotoTable.colTakenAt} DESC',
    );
    return rows.map(PhotoModel.fromMap).toList();
  }

  Future<int> update(PhotoModel photo) async {
    if (photo.id == null) return 0;
    final Database db = await _dbHelper.database;
    return db.update(
      PhotoTable.tableName,
      photo.toMap(includeId: false),
      where: '${PhotoTable.colId} = ?',
      whereArgs: [photo.id],
    );
  }

  Future<int> delete(int id) async {
    final Database db = await _dbHelper.database;
    return db.delete(
      PhotoTable.tableName,
      where: '${PhotoTable.colId} = ?',
      whereArgs: [id],
    );
  }
}
