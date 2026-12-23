import '../core/database/tables/photo_table.dart';

class PhotoModel {
  final int? id;
  final int personId;
  final String fileName;
  final String? caption;
  final String? takenAt;

  const PhotoModel({
    this.id,
    required this.personId,
    required this.fileName,
    this.caption,
    this.takenAt,
  });

  factory PhotoModel.fromMap(Map<String, dynamic> map) {
    return PhotoModel(
      id: map[PhotoTable.colId] as int?,
      personId: (map[PhotoTable.colPersonId] as int?) ?? 0,
      fileName: (map[PhotoTable.colFileName] as String?) ?? '',
      caption: map[PhotoTable.colCaption] as String?,
      takenAt: map[PhotoTable.colTakenAt] as String?,
    );
  }

  Map<String, dynamic> toMap({bool includeId = false}) {
    return {
      if (includeId && id != null) PhotoTable.colId: id,
      PhotoTable.colPersonId: personId,
      PhotoTable.colFileName: fileName,
      PhotoTable.colCaption: caption,
      PhotoTable.colTakenAt: takenAt,
    };
  }
}
