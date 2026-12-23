import 'person_table.dart';

class ParentChildTable {
  ParentChildTable._();

  static const String tableName = 'parent_child';
  static const String colId = 'id';
  static const String colParentId = 'parent_id';
  static const String colChildId = 'child_id';
  static const String colRelationship = 'relationship';

  static const String createTable = '''
    CREATE TABLE $tableName (
      $colId INTEGER PRIMARY KEY AUTOINCREMENT,
      $colParentId INTEGER NOT NULL,
      $colChildId INTEGER NOT NULL,
      $colRelationship TEXT,
      FOREIGN KEY ($colParentId) REFERENCES ${PersonTable.tableName}(${PersonTable.colId}) ON DELETE CASCADE,
      FOREIGN KEY ($colChildId) REFERENCES ${PersonTable.tableName}(${PersonTable.colId}) ON DELETE CASCADE
    )
  ''';
}
