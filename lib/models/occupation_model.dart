import '../core/database/tables/occupation_table.dart';

class OccupationModel {
  final int? id;
  final int personId;
  final String companyName;
  final String? position;
  final String? employmentType;
  final String? industry;
  final String? startDate;
  final String? endDate;
  final double? salary;
  final String? description;

  const OccupationModel({
    this.id,
    required this.personId,
    required this.companyName,
    this.position,
    this.employmentType,
    this.industry,
    this.startDate,
    this.endDate,
    this.salary,
    this.description,
  });

  factory OccupationModel.fromMap(Map<String, dynamic> map) {
    final rawSalary = map[OccupationTable.colSalary];
    final double? parsedSalary = rawSalary is num ? rawSalary.toDouble() : null;

    return OccupationModel(
      id: map[OccupationTable.colId] as int?,
      personId: (map[OccupationTable.colPersonId] as int?) ?? 0,
      companyName: (map[OccupationTable.colCompanyName] as String?) ?? '',
      position: map[OccupationTable.colPosition] as String?,
      employmentType: map[OccupationTable.colEmploymentType] as String?,
      industry: map[OccupationTable.colIndustry] as String?,
      startDate: map[OccupationTable.colStartDate] as String?,
      endDate: map[OccupationTable.colEndDate] as String?,
      salary: parsedSalary,
      description: map[OccupationTable.colDescription] as String?,
    );
  }

  Map<String, dynamic> toMap({bool includeId = false}) {
    return {
      if (includeId && id != null) OccupationTable.colId: id,
      OccupationTable.colPersonId: personId,
      OccupationTable.colCompanyName: companyName,
      OccupationTable.colPosition: position,
      OccupationTable.colEmploymentType: employmentType,
      OccupationTable.colIndustry: industry,
      OccupationTable.colStartDate: startDate,
      OccupationTable.colEndDate: endDate,
      OccupationTable.colSalary: salary,
      OccupationTable.colDescription: description,
    };
  }
}
