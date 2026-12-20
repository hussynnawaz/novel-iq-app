import 'package:cloud_firestore/cloud_firestore.dart';

class ResearchDocument {
  final String documentId;
  final String ownerId;
  final String projectId;
  final String title;
  final String originalFileName;
  final String storagePath;
  final String? downloadURL;
  final String mimeType;
  final int fileSize;
  final String status; // uploaded, queued, extracting, analysing, completed, failed
  final String? description;
  final String? category;
  final DateTime? uploadedAt;

  const ResearchDocument({
    required this.documentId,
    required this.ownerId,
    required this.projectId,
    required this.title,
    required this.originalFileName,
    required this.storagePath,
    this.downloadURL,
    required this.mimeType,
    required this.fileSize,
    required this.status,
    this.description,
    this.category,
    this.uploadedAt,
  });

  factory ResearchDocument.fromMap(Map<String, dynamic> map, String id) {
    return ResearchDocument(
      documentId: id,
      ownerId: (map['ownerId'] ?? '') as String,
      projectId: (map['projectId'] ?? '') as String,
      title: (map['title'] ?? '') as String,
      originalFileName: (map['originalFileName'] ?? '') as String,
      storagePath: (map['storagePath'] ?? '') as String,
      downloadURL: map['downloadURL'] as String?,
      mimeType: (map['mimeType'] ?? '') as String,
      fileSize: (map['fileSize'] ?? 0) as int,
      status: (map['status'] ?? 'uploaded') as String,
      description: map['description'] as String?,
      category: map['category'] as String?,
      uploadedAt: (map['uploadedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
        'ownerId': ownerId,
        'projectId': projectId,
        'title': title,
        'originalFileName': originalFileName,
        'storagePath': storagePath,
        'downloadURL': downloadURL,
        'mimeType': mimeType,
        'fileSize': fileSize,
        'status': status,
        'description': description,
        'category': category,
        'uploadedAt': uploadedAt != null ? Timestamp.fromDate(uploadedAt!) : FieldValue.serverTimestamp(),
      };
}
