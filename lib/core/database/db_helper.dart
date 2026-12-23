import 'package:sqflite/sqflite.dart';
import 'db_config.dart';
import 'tables/activity_log_table.dart';
import 'tables/address_table.dart';
import 'tables/document_table.dart';
import 'tables/education_table.dart';
import 'tables/event_table.dart';
import 'tables/family_table.dart';
import 'tables/marriage_table.dart';
import 'tables/note_table.dart';
import 'tables/occupation_table.dart';
import 'tables/parent_child_table.dart';
import 'tables/person_table.dart';
import 'tables/photo_table.dart';
import 'tables/user_table.dart';

import 'db_seeder.dart';

class DbHelper {
  DbHelper._internal();
  static final DbHelper instance = DbHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path = await DbConfig.getDatabasePath();

    return await openDatabase(
      path,
      version: DbConfig.dbVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    final batch = db.batch();

    // 1. Tabel induk terlebih dahulu
    batch.execute(UserTable.createTable);
    batch.execute(PersonTable.createTable);
    batch.execute(FamilyTable.createTable);

    // 2. Relasi & data turunan person / user
    batch.execute(MarriageTable.createTable);
    batch.execute(ParentChildTable.createTable);
    batch.execute(AddressTable.createTable);
    batch.execute(EducationTable.createTable);
    batch.execute(OccupationTable.createTable);
    batch.execute(EventTable.createTable);
    batch.execute(PhotoTable.createTable);
    batch.execute(DocumentTable.createTable);
    batch.execute(NoteTable.createTable);
    batch.execute(ActivityLogTable.createTable);

    await batch.commit(noResult: true);
    await DbSeeder.seedInitialData(db);
      
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Tempat migrasi skema saat DbConfig.dbVersion dinaikkan
  }

  Future<void> closeDatabase() async {
    final db = _database;
    if (db != null && db.isOpen) {
      await db.close();
      _database = null;
    }
  }
}
