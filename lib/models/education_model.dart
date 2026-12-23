import '../core/database/tables/education_table.dart';

class EducationModel {
  final int? id;
  final int personId;
  final String schoolName;
  final String? level;
  final String? major;
  final String? status;
  final int? startYear;
  final int? endYear;
  final String? description;

  const EducationModel({
    this.id,
    required this.personId,
    required this.schoolName,
    this.level,
    this.major,
    this.status,
    this.startYear,
    this.endYear,
    this.description,
  });

  factory EducationModel.fromMap(Map<String, dynamic> map) {
    return EducationModel(
      id: map[EducationTable.colId] as int?,
      personId: (map[EducationTable.colPersonId] as int?) ?? 0,
      schoolName: (map[EducationTable.colSchoolName] as String?) ?? '',
      level: map[EducationTable.colLevel] as String?,
      major: map[EducationTable.colMajor] as String?,
      status: map[EducationTable.colStatus] as String?,
      startYear: map[EducationTable.colStartYear] as int?,
      endYear: map[EducationTable.colEndYear] as int?,
      description: map[EducationTable.colDescription] as String?,
    );
  }

  Map<String, dynamic> toMap({bool includeId = false}) {
    return {
      if (includeId && id != null) EducationTable.colId: id,
      EducationTable.colPersonId: personId,
      EducationTable.colSchoolName: schoolName,
      EducationTable.colLevel: level,
      EducationTable.colMajor: major,
      EducationTable.colStatus: status,
      EducationTable.colStartYear: startYear,
      EducationTable.colEndYear: endYear,
      EducationTable.colDescription: description,
    };
  }
}
