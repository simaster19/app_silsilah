import 'package:sqflite/sqflite.dart';
import '../core/database/db_helper.dart';
import '../core/database/tables/event_table.dart';
import '../models/event_model.dart';

class EventRepository {
  final DbHelper _dbHelper;

  EventRepository({DbHelper? dbHelper})
      : _dbHelper = dbHelper ?? DbHelper.instance;

  Future<int> insert(EventModel event) async {
    final Database db = await _dbHelper.database;
    return db.insert(
      EventTable.tableName,
      event.toMap(includeId: false),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<List<EventModel>> getByPersonId(int personId) async {
    final Database db = await _dbHelper.database;
    final rows = await db.query(
      EventTable.tableName,
      where: '${EventTable.colPersonId} = ?',
      whereArgs: [personId],
      orderBy: '${EventTable.colEventDate} DESC',
    );
    return rows.map(EventModel.fromMap).toList();
  }

  Future<int> update(EventModel event) async {
    if (event.id == null) return 0;
    final Database db = await _dbHelper.database;
    return db.update(
      EventTable.tableName,
      event.toMap(includeId: false),
      where: '${EventTable.colId} = ?',
      whereArgs: [event.id],
    );
  }

  Future<int> delete(int id) async {
    final Database db = await _dbHelper.database;
    return db.delete(
      EventTable.tableName,
      where: '${EventTable.colId} = ?',
      whereArgs: [id],
    );
  }
}
