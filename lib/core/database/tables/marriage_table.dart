import 'person_table.dart';

class MarriageTable {
  MarriageTable._();

  static const String tableName = 'marriages';
  static const String colId = 'id';
  static const String colHusbandId = 'husband_id';
  static const String colWifeId = 'wife_id';
  static const String colMarriageDate = 'marriage_date';
  static const String colMarriagePlace = 'marriage_place';
  static const String colDivorceDate = 'divorce_date';
  static const String colStatus = 'status';
  static const String colNotes = 'notes';

  static const String createTable = '''
    CREATE TABLE $tableName (
      $colId INTEGER PRIMARY KEY AUTOINCREMENT,
      $colHusbandId INTEGER NOT NULL,
      $colWifeId INTEGER NOT NULL,
      $colMarriageDate TEXT,
      $colMarriagePlace TEXT,
      $colDivorceDate TEXT,
      $colStatus TEXT,
      $colNotes TEXT,
      FOREIGN KEY ($colHusbandId) REFERENCES ${PersonTable.tableName}(${PersonTable.colId}) ON DELETE CASCADE,
      FOREIGN KEY ($colWifeId) REFERENCES ${PersonTable.tableName}(${PersonTable.colId}) ON DELETE CASCADE
    )
  ''';
}
