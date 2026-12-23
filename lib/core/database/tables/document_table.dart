import 'person_table.dart';

class DocumentTable {
  DocumentTable._();

  static const String tableName = 'documents';
  static const String colId = 'id';
  static const String colPersonId = 'person_id';
  static const String colDocumentType = 'document_type';
  static const String colDocumentNumber = 'document_number';
  static const String colFileName = 'file_name';
  static const String colIssuedAt = 'issued_at';
  static const String colDescription = 'description';

  static const String createTable = '''
    CREATE TABLE $tableName (
      $colId INTEGER PRIMARY KEY AUTOINCREMENT,
      $colPersonId INTEGER NOT NULL,
      $colDocumentType TEXT,
      $colDocumentNumber TEXT,
      $colFileName TEXT NOT NULL,
      $colIssuedAt TEXT,
      $colDescription TEXT,
      FOREIGN KEY ($colPersonId) REFERENCES ${PersonTable.tableName}(${PersonTable.colId}) ON DELETE CASCADE
    )
  ''';
}
