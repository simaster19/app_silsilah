import 'person_table.dart';

class PhotoTable {
  PhotoTable._();

  static const String tableName = 'photos';
  static const String colId = 'id';
  static const String colPersonId = 'person_id';
  static const String colFileName = 'file_name';
  static const String colCaption = 'caption';
  static const String colTakenAt = 'taken_at';

  static const String createTable = '''
    CREATE TABLE $tableName (
      $colId INTEGER PRIMARY KEY AUTOINCREMENT,
      $colPersonId INTEGER NOT NULL,
      $colFileName TEXT NOT NULL,
      $colCaption TEXT,
      $colTakenAt TEXT,
      FOREIGN KEY ($colPersonId) REFERENCES ${PersonTable.tableName}(${PersonTable.colId}) ON DELETE CASCADE
    )
  ''';
}
