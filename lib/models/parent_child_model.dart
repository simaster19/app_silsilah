import '../core/database/tables/parent_child_table.dart';

class ParentChildModel {
  final int? id;
  final int parentId;
  final int childId;
  final String? relationship;

  const ParentChildModel({
    this.id,
    required this.parentId,
    required this.childId,
    this.relationship,
  });

  factory ParentChildModel.fromMap(Map<String, dynamic> map) {
    return ParentChildModel(
      id: map[ParentChildTable.colId] as int?,
      parentId: (map[ParentChildTable.colParentId] as int?) ?? 0,
      childId: (map[ParentChildTable.colChildId] as int?) ?? 0,
      relationship: map[ParentChildTable.colRelationship] as String?,
    );
  }

  Map<String, dynamic> toMap({bool includeId = false}) {
    return {
      if (includeId && id != null) ParentChildTable.colId: id,
      ParentChildTable.colParentId: parentId,
      ParentChildTable.colChildId: childId,
      ParentChildTable.colRelationship: relationship,
    };
  }
}
