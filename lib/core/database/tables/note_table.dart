import 'person_table.dart';

class NoteTable {
  NoteTable._();

  static const String tableName = 'notes';
  static const String colId = 'id';
  static const String colPersonId = 'person_id';
  static const String colTitle = 'title';
  static const String colContent = 'content';

  static const String createTable = '''
    CREATE TABLE $tableName (
      $colId INTEGER PRIMARY KEY AUTOINCREMENT,
      $colPersonId INTEGER NOT NULL,
      $colTitle TEXT NOT NULL,
      $colContent TEXT NOT NULL,
      FOREIGN KEY ($colPersonId) REFERENCES ${PersonTable.tableName}(${PersonTable.colId}) ON DELETE CASCADE
    )
  ''';
}
