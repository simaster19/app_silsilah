import "user_table.dart";
import "family_table.dart";

class PersonTable {
    PersonTable._();

    static const String tableName = "persons";
    static const String colId = "id";
    static const String colFamilyId = "family_id";
    static const String colUserId = "user_id";
    static const String colNik = "nik";
    static const String colFullName = "full_name";
    static const String colNickname = "nickname";
    static const String colGender = "gender";
    static const String colBirthPlace = "birth_place";
    static const String colBirthDate = "birth_date";
    static const String colReligion = "religion";
    static const String colBloodType = "blood_type";
    static const String colMartialStatus = "martial_status";
    static const String colLifeStatus = "life_status";
    static const String colDeathDate = "death_date";
    static const String colPhone = "phone";
    static const String colEmail = "email";
    static const String colPhoto = "photo";
    static const String colBiography = "biography";

    static const createTable = '''
        CREATE TABLE $tableName (
            $colId INTEGER PRIMARY KEY AUTOINCREMENT,
            $colFamilyId INTEGER NOT NULL,
            $colUserId INTEGER,
            $colNik TEXT,
            $colFullName TEXT,
            $colNickname TEXT,
            $colGender TEXT,
            $colBirthPlace TEXT,
            $colBirthDate TEXT,
            $colReligion TEXT,
            $colBloodType TEXT,
            $colMartialStatus TEXT,
            $colLifeStatus TEXT,
            $colDeathDate TEXT,
            $colPhone TEXT,
            $colEmail TEXT,
            $colPhoto TEXT,
            $colBiography TEXT,
            FOREIGN KEY ($colFamilyId) REFERENCES ${FamilyTable.tableName} (${FamilyTable.colId}) ON DELETE CASCADE,
            FOREIGN KEY ($colUserId) REFERENCES ${UserTable.tableName} (${UserTable.colId}) ON DELETE SET NULL
        
        )
    ''';
}