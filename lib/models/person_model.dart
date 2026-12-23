import '../core/database/tables/person_table.dart';

class PersonModel {
  final int? id;
  final int familyId;
  final int? userId;
  final String? nik;
  final String fullName;
  final String? nickname;
  final String? gender;
  final String? birthPlace;
  final String? birthDate;
  final String? religion;
  final String? bloodType;
  final String? maritalStatus;
  final String? lifeStatus;
  final String? deathDate;
  final String? phone;
  final String? email;
  final String? photo;
  final String? biography;

  const PersonModel({
    this.id,
    required this.familyId,
    this.userId,
    this.nik,
    required this.fullName,
    this.nickname,
    this.gender,
    this.birthPlace,
    this.birthDate,
    this.religion,
    this.bloodType,
    this.maritalStatus,
    this.lifeStatus,
    this.deathDate,
    this.phone,
    this.email,
    this.photo,
    this.biography,
  });

  factory PersonModel.fromMap(Map<String, dynamic> map) {
    return PersonModel(
      id: map[PersonTable.colId] as int?,
      familyId: (map[PersonTable.colFamilyId] as int?) ?? 0,
      userId: map[PersonTable.colUserId] as int?,
      nik: map[PersonTable.colNik] as String?,
      fullName: (map[PersonTable.colFullName] as String?) ?? '',
      nickname: map[PersonTable.colNickname] as String?,
      gender: map[PersonTable.colGender] as String?,
      birthPlace: map[PersonTable.colBirthPlace] as String?,
      birthDate: map[PersonTable.colBirthDate] as String?,
      religion: map[PersonTable.colReligion] as String?,
      bloodType: map[PersonTable.colBloodType] as String?,
      maritalStatus: map[PersonTable.colMartialStatus] as String?,
      lifeStatus: map[PersonTable.colLifeStatus] as String?,
      deathDate: map[PersonTable.colDeathDate] as String?,
      phone: map[PersonTable.colPhone] as String?,
      email: map[PersonTable.colEmail] as String?,
      photo: map[PersonTable.colPhoto] as String?,
      biography: map[PersonTable.colBiography] as String?,
    );
  }

  Map<String, dynamic> toMap({bool includeId = false}) {
    return {
      if (includeId && id != null) PersonTable.colId: id,
      PersonTable.colFamilyId: familyId,
      PersonTable.colUserId: userId,
      PersonTable.colNik: nik,
      PersonTable.colFullName: fullName,
      PersonTable.colNickname: nickname,
      PersonTable.colGender: gender,
      PersonTable.colBirthPlace: birthPlace,
      PersonTable.colBirthDate: birthDate,
      PersonTable.colReligion: religion,
      PersonTable.colBloodType: bloodType,
      PersonTable.colMartialStatus: maritalStatus,
      PersonTable.colLifeStatus: lifeStatus,
      PersonTable.colDeathDate: deathDate,
      PersonTable.colPhone: phone,
      PersonTable.colEmail: email,
      PersonTable.colPhoto: photo,
      PersonTable.colBiography: biography,
    };
  }
}
