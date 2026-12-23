import '../core/database/tables/marriage_table.dart';

class MarriageModel {
  final int? id;
  final int husbandId;
  final int wifeId;
  final String? marriageDate;
  final String? marriagePlace;
  final String? divorceDate;
  final String? status;
  final String? notes;

  const MarriageModel({
    this.id,
    required this.husbandId,
    required this.wifeId,
    this.marriageDate,
    this.marriagePlace,
    this.divorceDate,
    this.status,
    this.notes,
  });

  factory MarriageModel.fromMap(Map<String, dynamic> map) {
    return MarriageModel(
      id: map[MarriageTable.colId] as int?,
      husbandId: (map[MarriageTable.colHusbandId] as int?) ?? 0,
      wifeId: (map[MarriageTable.colWifeId] as int?) ?? 0,
      marriageDate: map[MarriageTable.colMarriageDate] as String?,
      marriagePlace: map[MarriageTable.colMarriagePlace] as String?,
      divorceDate: map[MarriageTable.colDivorceDate] as String?,
      status: map[MarriageTable.colStatus] as String?,
      notes: map[MarriageTable.colNotes] as String?,
    );
  }

  Map<String, dynamic> toMap({bool includeId = false}) {
    return {
      if (includeId && id != null) MarriageTable.colId: id,
      MarriageTable.colHusbandId: husbandId,
      MarriageTable.colWifeId: wifeId,
      MarriageTable.colMarriageDate: marriageDate,
      MarriageTable.colMarriagePlace: marriagePlace,
      MarriageTable.colDivorceDate: divorceDate,
      MarriageTable.colStatus: status,
      MarriageTable.colNotes: notes,
    };
  }
}
