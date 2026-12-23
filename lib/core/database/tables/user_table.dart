class UserTable {
    UserTable._();

    static const String tableName = "users";
    static const String colId = "id";
    static const String colName = "name";
    static const String colEmail = "email";
    static const String colPassword = "password";
    static const String colGoogleId = "google_id";
    static const String colAuthProvider = "auth_provider";
    static const String colAvatarUrl = "avatar_url";
    static const String colEmailVerifiedAt = "email_verified_at";
    static const String colRememberToken = "remember_token";
    static const String colCreatedAt = "created_at";
    static const String colUpdatedAt = "updated_at";

    static const String createTable = ''' 
        CREATE TABLE $tableName (
            $colId INTEGER PRIMARY KEY AUTOINCREMENT,
            $colName TEXT NOT NULL,
            $colEmail TEXT NOT NULL UNIQUE,
            $colPassword TEXT NULL,
            $colGoogleId TEXT NOT NULL UNIQUE,
            $colAuthProvider TEXT NOT NULL DEFAULT 'email',
            $colAvatarUrl TEXT NULL,
            $colEmailVerifiedAt TEXT NULL,
            $colRememberToken TEXT NULL,
            $colCreatedAt TEXT NULL,
            $colUpdatedAt TEXT NULL,
            
        )
        ''';
    
}