import 'person_table.dart';

class EducationTable {
  EducationTable._();

  static const String tableName = 'educations';
  static const String colId = 'id';
  static const String colPersonId = 'person_id';
  static const String colSchoolName = 'school_name';
  static const String colLevel = 'level';
  static const String colMajor = 'major';
  static const String colStatus = 'status';
  static const String colStartYear = 'start_year';
  static const String colEndYear = 'end_year';
  static const String colDescription = 'descryption';

  static const String createTable = '''
    CREATE TABLE $tableName (
      $colId INTEGER PRIMARY KEY AUTOINCREMENT,
      $colPersonId INTEGER NOT NULL,
      $colSchoolName TEXT NOT NULL,
      $colLevel TEXT,
      $colMajor TEXT,
      $colStatus TEXT,
      $colStartYear INTEGER,
      $colEndYear INTEGER,
      $colDescription TEXT,
      FOREIGN KEY ($colPersonId) REFERENCES ${PersonTable.tableName}(${PersonTable.colId}) ON DELETE CASCADE
    )
  ''';
}
