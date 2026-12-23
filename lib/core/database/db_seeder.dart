import 'package:sqflite/sqflite.dart';
import 'tables/family_table.dart';
import 'tables/marriage_table.dart';
import 'tables/parent_child_table.dart';
import 'tables/person_table.dart';
import 'tables/user_table.dart';

class DbSeeder {
  DbSeeder._();

  static Future<void> seedInitialData(Database db) async {
    final now = DateTime.now().toIso8601String();

    await db.transaction((txn) async {
      // 1. User contoh (login email manual)
      final userId = await txn.insert(
        UserTable.tableName,
        {
          UserTable.colName: 'Admin Keluarga',
          UserTable.colEmail: 'admin@appku.local',
          UserTable.colPassword: 'hash_password_disini', // ganti dengan hash asli
          UserTable.colAuthProvider: 'email',
          UserTable.colCreatedAt: now,
          UserTable.colUpdatedAt: now,
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );

      // Pastikan dapat userId meskipun data sudah pernah masuk
      final effectiveUserId = userId == 0 ? 1 : userId;

      // 2. Keluarga contoh
      final familyId = await txn.insert(
        FamilyTable.tableName,
        {
          FamilyTable.colFamilyName: 'Keluarga Besar Wijaya',
          FamilyTable.colDescription: 'Data contoh awal silsilah keluarga',
          FamilyTable.colFamilyCode: 'KEL-WJY-01',
          FamilyTable.colIsActive: 1,
          FamilyTable.colCreatedBy: effectiveUserId,
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );

      final effectiveFamilyId = familyId == 0 ? 1 : familyId;

      // 3. Anggota keluarga (5 orang, 3 generasi)
      final idKakek = await txn.insert(
        PersonTable.tableName,
        {
          PersonTable.colFamilyId: effectiveFamilyId,
          PersonTable.colFullName: 'H. Soekarno Wijaya',
          PersonTable.colNickname: 'Mbah Kakung',
          PersonTable.colGender: 'L',
          PersonTable.colBirthPlace: 'Semarang',
          PersonTable.colBirthDate: '1945-08-17',
          PersonTable.colLifeStatus: 'Wafat',
          PersonTable.colDeathDate: '2018-03-10',
        },
      );

      final idNenek = await txn.insert(
        PersonTable.tableName,
        {
          PersonTable.colFamilyId: effectiveFamilyId,
          PersonTable.colFullName: 'Hj. Sri Rahayu',
          PersonTable.colNickname: 'Mbah Putri',
          PersonTable.colGender: 'P',
          PersonTable.colBirthPlace: 'Kendal',
          PersonTable.colBirthDate: '1948-11-02',
          PersonTable.colLifeStatus: 'Hidup',
        },
      );

      final idAyah = await txn.insert(
        PersonTable.tableName,
        {
          PersonTable.colFamilyId: effectiveFamilyId,
          PersonTable.colUserId: effectiveUserId,
          PersonTable.colFullName: 'Bambang Wijaya',
          PersonTable.colNickname: 'Mas Bambang',
          PersonTable.colGender: 'L',
          PersonTable.colBirthPlace: 'Semarang',
          PersonTable.colBirthDate: '1972-04-21',
          PersonTable.colLifeStatus: 'Hidup',
        },
      );

      final idIbu = await txn.insert(
        PersonTable.tableName,
        {
          PersonTable.colFamilyId: effectiveFamilyId,
          PersonTable.colFullName: 'Rina Kusuma',
          PersonTable.colNickname: 'Mbak Rina',
          PersonTable.colGender: 'P',
          PersonTable.colBirthPlace: 'Demak',
          PersonTable.colBirthDate: '1975-09-14',
          PersonTable.colLifeStatus: 'Hidup',
        },
      );

      final idAnak = await txn.insert(
        PersonTable.tableName,
        {
          PersonTable.colFamilyId: effectiveFamilyId,
          PersonTable.colFullName: 'Dimas Pratama Wijaya',
          PersonTable.colNickname: 'Dimas',
          PersonTable.colGender: 'L',
          PersonTable.colBirthPlace: 'Semarang',
          PersonTable.colBirthDate: '2001-01-19',
          PersonTable.colLifeStatus: 'Hidup',
        },
      );

      // 4. Data pernikahan (marriages)
      await txn.insert(MarriageTable.tableName, {
        MarriageTable.colHusbandId: idKakek,
        MarriageTable.colWifeId: idNenek,
        MarriageTable.colMarriageDate: '1969-05-12',
        MarriageTable.colMarriagePlace: 'Semarang',
        MarriageTable.colStatus: 'Cerai Mati',
      });

      await txn.insert(MarriageTable.tableName, {
        MarriageTable.colHusbandId: idAyah,
        MarriageTable.colWifeId: idIbu,
        MarriageTable.colMarriageDate: '1999-10-08',
        MarriageTable.colMarriagePlace: 'Demak',
        MarriageTable.colStatus: 'Menikah',
      });

      // 5. Relasi orang tua - anak (parent_child)
      await txn.insert(ParentChildTable.tableName, {
        ParentChildTable.colParentId: idKakek,
        ParentChildTable.colChildId: idAyah,
        ParentChildTable.colRelationship: 'Ayah Kandung',
      });
      await txn.insert(ParentChildTable.tableName, {
        ParentChildTable.colParentId: idNenek,
        ParentChildTable.colChildId: idAyah,
        ParentChildTable.colRelationship: 'Ibu Kandung',
      });
      await txn.insert(ParentChildTable.tableName, {
        ParentChildTable.colParentId: idAyah,
        ParentChildTable.colChildId: idAnak,
        ParentChildTable.colRelationship: 'Ayah Kandung',
      });
      await txn.insert(ParentChildTable.tableName, {
        ParentChildTable.colParentId: idIbu,
        ParentChildTable.colChildId: idAnak,
        ParentChildTable.colRelationship: 'Ibu Kandung',
      });
    });
  }
}
