import 'package:sqflite/sqflite.dart';
import '../core/database/db_helper.dart';
import '../core/database/tables/address_table.dart';
import '../models/address_model.dart';

class AddressRepository {
  final DbHelper _dbHelper;

  AddressRepository({DbHelper? dbHelper})
      : _dbHelper = dbHelper ?? DbHelper.instance;

  Future<int> insert(AddressModel address) async {
    final Database db = await _dbHelper.database;
    return db.insert(
      AddressTable.tableName,
      address.toMap(includeId: false),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<List<AddressModel>> getByPersonId(int personId) async {
    final Database db = await _dbHelper.database;
    final rows = await db.query(
      AddressTable.tableName,
      where: '${AddressTable.colPersonId} = ?',
      whereArgs: [personId],
      orderBy: '${AddressTable.colIsCurrent} DESC, ${AddressTable.colId} DESC',
    );
    return rows.map(AddressModel.fromMap).toList();
  }

  Future<AddressModel?> getCurrentByPersonId(int personId) async {
    final Database db = await _dbHelper.database;
    final rows = await db.query(
      AddressTable.tableName,
      where: '${AddressTable.colPersonId} = ? AND ${AddressTable.colIsCurrent} = ?',
      whereArgs: [personId, 1],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return AddressModel.fromMap(rows.first);
  }

  Future<int> update(AddressModel address) async {
    if (address.id == null) return 0;
    final Database db = await _dbHelper.database;
    return db.update(
      AddressTable.tableName,
      address.toMap(includeId: false),
      where: '${AddressTable.colId} = ?',
      whereArgs: [address.id],
    );
  }

  Future<int> delete(int id) async {
    final Database db = await _dbHelper.database;
    return db.delete(
      AddressTable.tableName,
      where: '${AddressTable.colId} = ?',
      whereArgs: [id],
    );
  }
}
