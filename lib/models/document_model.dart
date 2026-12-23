import '../core/database/tables/document_table.dart';

class DocumentModel {
  final int? id;
  final int personId;
  final String? documentType;
  final String? documentNumber;
  final String fileName;
  final String? issuedAt;
  final String? description;

  const DocumentModel({
    this.id,
    required this.personId,
    this.documentType,
    this.documentNumber,
    required this.fileName,
    this.issuedAt,
    this.description,
  });

  factory DocumentModel.fromMap(Map<String, dynamic> map) {
    return DocumentModel(
      id: map[DocumentTable.colId] as int?,
      personId: (map[DocumentTable.colPersonId] as int?) ?? 0,
      documentType: map[DocumentTable.colDocumentType] as String?,
      documentNumber: map[DocumentTable.colDocumentNumber] as String?,
      fileName: (map[DocumentTable.colFileName] as String?) ?? '',
      issuedAt: map[DocumentTable.colIssuedAt] as String?,
      description: map[DocumentTable.colDescription] as String?,
    );
  }

  Map<String, dynamic> toMap({bool includeId = false}) {
    return {
      if (includeId && id != null) DocumentTable.colId: id,
      DocumentTable.colPersonId: personId,
      DocumentTable.colDocumentType: documentType,
      DocumentTable.colDocumentNumber: documentNumber,
      DocumentTable.colFileName: fileName,
      DocumentTable.colIssuedAt: issuedAt,
      DocumentTable.colDescription: description,
    };
  }
}
