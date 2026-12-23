import 'package:sqflite/sqflite.dart';
import '../core/database/db_helper.dart';
import '../core/database/tables/note_table.dart';
import '../models/note_model.dart';

class NoteRepository {
  final DbHelper _dbHelper;

  NoteRepository({DbHelper? dbHelper})
      : _dbHelper = dbHelper ?? DbHelper.instance;

  Future<int> insert(NoteModel note) async {
    final Database db = await _dbHelper.database;
    return db.insert(
      NoteTable.tableName,
      note.toMap(includeId: false),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<List<NoteModel>> getByPersonId(int personId) async {
    final Database db = await _dbHelper.database;
    final rows = await db.query(
      NoteTable.tableName,
      where: '${NoteTable.colPersonId} = ?',
      whereArgs: [personId],
      orderBy: '${NoteTable.colId} DESC',
    );
    return rows.map(NoteModel.fromMap).toList();
  }

  Future<int> update(NoteModel note) async {
    if (note.id == null) return 0;
    final Database db = await _dbHelper.database;
    return db.update(
      NoteTable.tableName,
      note.toMap(includeId: false),
      where: '${NoteTable.colId} = ?',
      whereArgs: [note.id],
    );
  }

  Future<int> delete(int id) async {
    final Database db = await _dbHelper.database;
    return db.delete(
      NoteTable.tableName,
      where: '${NoteTable.colId} = ?',
      whereArgs: [id],
    );
  }
}
