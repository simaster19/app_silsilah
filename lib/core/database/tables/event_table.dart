import 'person_table.dart';

class EventTable {
  EventTable._();

  static const String tableName = 'events';
  static const String colId = 'id';
  static const String colPersonId = 'person_id';
  static const String colEventType = 'event_type';
  static const String colTitle = 'title';
  static const String colDescription = 'descryption';
  static const String colEventDate = 'event_date';
  static const String colEventPlace = 'event_place';

  static const String createTable = '''
    CREATE TABLE $tableName (
      $colId INTEGER PRIMARY KEY AUTOINCREMENT,
      $colPersonId INTEGER NOT NULL,
      $colEventType TEXT,
      $colTitle TEXT NOT NULL,
      $colDescription TEXT,
      $colEventDate TEXT,
      $colEventPlace TEXT,
      FOREIGN KEY ($colPersonId) REFERENCES ${PersonTable.tableName}(${PersonTable.colId}) ON DELETE CASCADE
    )
  ''';
}
