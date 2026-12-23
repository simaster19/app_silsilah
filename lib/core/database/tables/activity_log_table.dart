import 'user_table.dart';

class ActivityLogTable {
  ActivityLogTable._();

  static const String tableName = 'activity_logs';
  static const String colId = 'id';
  static const String colUserId = 'user_id';
  static const String colActivity = 'activity';
  static const String colIpAddress = 'ip_address';
  static const String colUserAgent = 'user_agent';

  static const String createTable = '''
    CREATE TABLE $tableName (
      $colId INTEGER PRIMARY KEY AUTOINCREMENT,
      $colUserId INTEGER NOT NULL,
      $colActivity TEXT NOT NULL,
      $colIpAddress TEXT,
      $colUserAgent TEXT,
      FOREIGN KEY ($colUserId) REFERENCES ${UserTable.tableName}(${UserTable.colId}) ON DELETE CASCADE
    )
  ''';
}
