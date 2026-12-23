import '../core/database/tables/family_table.dart';

class FamilyModel {
  final int? id;
  final String familyName;
  final String? description;
  final String familyCode;
  final bool isActive;
  final int createdBy;

  const FamilyModel({
    this.id,
    required this.familyName,
    this.description,
    required this.familyCode,
    this.isActive = true,
    required this.createdBy,
  });

  factory FamilyModel.fromMap(Map<String, dynamic> map) {
    final rawActive = map[FamilyTable.colIsActive];
    final bool active = rawActive is bool
        ? rawActive
        : rawActive is int
            ? rawActive == 1
            : true;

    return FamilyModel(
      id: map[FamilyTable.colId] as int?,
      familyName: (map[FamilyTable.colFamilyName] as String?) ?? '',
      description: map[FamilyTable.colDescription] as String?,
      familyCode: (map[FamilyTable.colFamilyCode] as String?) ?? '',
      isActive: active,
      createdBy: (map[FamilyTable.colCreatedBy] as int?) ?? 0,
    );
  }

  Map<String, dynamic> toMap({bool includeId = false}) {
    return {
      if (includeId && id != null) FamilyTable.colId: id,
      FamilyTable.colFamilyName: familyName,
      FamilyTable.colDescription: description,
      FamilyTable.colFamilyCode: familyCode,
      FamilyTable.colIsActive: isActive ? 1 : 0,
      FamilyTable.colCreatedBy: createdBy,
    };
  }
}
