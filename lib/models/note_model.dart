import '../core/database/tables/note_table.dart';

class NoteModel {
  final int? id;
  final int personId;
  final String title;
  final String content;

  const NoteModel({
    this.id,
    required this.personId,
    required this.title,
    required this.content,
  });

  factory NoteModel.fromMap(Map<String, dynamic> map) {
    return NoteModel(
      id: map[NoteTable.colId] as int?,
      personId: (map[NoteTable.colPersonId] as int?) ?? 0,
      title: (map[NoteTable.colTitle] as String?) ?? '',
      content: (map[NoteTable.colContent] as String?) ?? '',
    );
  }

  Map<String, dynamic> toMap({bool includeId = false}) {
    return {
      if (includeId && id != null) NoteTable.colId: id,
      NoteTable.colPersonId: personId,
      NoteTable.colTitle: title,
      NoteTable.colContent: content,
    };
  }
}
