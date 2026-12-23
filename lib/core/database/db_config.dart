import "package:path/path.dart";
//import "package:sqflite/sqflite.dart";


class DbConfig{
  DbConfig._();

  static const String dbName="silsilah_db";
  static const int dbVersion =1;

  static Future<String> getDatabasePath() async{
      final databasesPath = await getDatabasePath();
      return join(databasesPath,dbName);
  }
  
}