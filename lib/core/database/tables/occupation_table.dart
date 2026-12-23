import 'person_table.dart';

class OccupationTable {
  OccupationTable._();

  static const String tableName = 'occupations';
  static const String colId = 'id';
  static const String colPersonId = 'person_id';
  static const String colCompanyName = 'company_name';
  static const String colPosition = 'position';
  static const String colEmploymentType = 'employment_type';
  static const String colIndustry = 'industry';
  static const String colStartDate = 'start_date';
  static const String colEndDate = 'end_date';
  static const String colSalary = 'salary';
  static const String colDescription = 'description';

  static const String createTable = '''
    CREATE TABLE $tableName (
      $colId INTEGER PRIMARY KEY AUTOINCREMENT,
      $colPersonId INTEGER NOT NULL,
      $colCompanyName TEXT NOT NULL,
      $colPosition TEXT,
      $colEmploymentType TEXT,
      $colIndustry TEXT,
      $colStartDate TEXT,
      $colEndDate TEXT,
      $colSalary REAL,
      $colDescription TEXT,
      FOREIGN KEY ($colPersonId) REFERENCES ${PersonTable.tableName}(${PersonTable.colId}) ON DELETE CASCADE
    )
  ''';
}
