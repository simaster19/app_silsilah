import "user_table.dart";

class FamilyTable {
    FamilyTable._();

    static const String tableName = "families";
    static const String colId = "id";
    static const String colFamilyName = "family_name";
    static const String colDescription = "description";
    static const String colFamilyCode = "family_code";
    static const String colIsActive = "is_active";
    static const String colCreatedBy = "created_by";

    static const String createTable = '''
        CREATE TABLE $tableName (
            $colId INTEGER PRIMARY KEY AUTOINCREMENT,
            $colFamilyName TEXT NOT NULL,
            $colDescription TEXT NULL,
            $colFamilyCode TEXT NOT NULL,
            $colIsActive INTEGER NOT NULL DEFAULT 1,
            $colCreatedBy INTEGER NOT NULL,
            FOREIGN KEY ($colCreatedBy) REFERENCES ${UserTable.tableName} (${UserTable.colId}) ON DELETE RESTRICT
        )
    ''';
}