import 'person_table.dart';

class AddressTable {
  AddressTable._();

  static const String tableName = 'addresses';
  static const String colId = 'id';
  static const String colPersonId = 'person_id';
  static const String colAddress = 'address';
  static const String colRt = 'rt';
  static const String colRw = 'rw';
  static const String colCity = 'city';
  static const String colProvince = 'province';
  static const String colPostalCode = 'postal_code';
  static const String colCountry = 'country';
  static const String colIsCurrent = 'is_current';

  static const String createTable = '''
    CREATE TABLE $tableName (
      $colId INTEGER PRIMARY KEY AUTOINCREMENT,
      $colPersonId INTEGER NOT NULL,
      $colAddress TEXT NOT NULL,
      $colRt TEXT,
      $colRw TEXT,
      $colCity TEXT,
      $colProvince TEXT,
      $colPostalCode TEXT,
      $colCountry TEXT,
      $colIsCurrent INTEGER NOT NULL DEFAULT 0,
      FOREIGN KEY ($colPersonId) REFERENCES ${PersonTable.tableName}(${PersonTable.colId}) ON DELETE CASCADE
    )
  ''';
}
