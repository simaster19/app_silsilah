import 'package:sqflite/sqflite.dart';
import '../core/database/db_helper.dart';
import '../core/database/tables/document_table.dart';
import '../models/document_model.dart';

class DocumentRepository {
  final DbHelper _dbHelper;

  DocumentRepository({DbHelper? dbHelper})
      : _dbHelper = dbHelper ?? DbHelper.instance;

  Future<int> insert(DocumentModel document) async {
    final Database db = await _dbHelper.database;
    return db.insert(
      DocumentTable.tableName,
      document.toMap(includeId: false),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<List<DocumentModel>> getByPersonId(int personId) async {
    final Database db = await _dbHelper.database;
    final rows = await db.query(
      DocumentTable.tableName,
      where: '${DocumentTable.colPersonId} = ?',
      whereArgs: [personId],
      orderBy: '${DocumentTable.colIssuedAt} DESC',
    );
    return rows.map(DocumentModel.fromMap).toList();
  }

  Future<int> update(DocumentModel document) async {
    if (document.id == null) return 0;
    final Database db = await _dbHelper.database;
    return db.update(
      DocumentTable.tableName,
      document.toMap(includeId: false),
      where: '${DocumentTable.colId} = ?',
      whereArgs: [document.id],
    );
  }

  Future<int> delete(int id) async {
    final Database db = await _dbHelper.database;
    return db.delete(
      DocumentTable.tableName,
      where: '${DocumentTable.colId} = ?',
      whereArgs: [id],
    );
  }
}
