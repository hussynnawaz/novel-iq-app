import 'package:cloud_firestore/cloud_firestore.dart';

class ResearchProject {
  final String projectId;
  final String ownerId;
  final String? institutionId;
  final String title;
  final String researchArea;
  final String category;
  final String abstract;
  final String problemStatement;
  final String objectives;
  final String proposedSolution;
  final List<String> keywords;
  final String status; // draft, active, archived
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ResearchProject({
    required this.projectId,
    required this.ownerId,
    this.institutionId,
    required this.title,
    required this.researchArea,
    required this.category,
    required this.abstract,
    required this.problemStatement,
    required this.objectives,
    required this.proposedSolution,
    required this.keywords,
    required this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory ResearchProject.fromMap(Map<String, dynamic> map, String id) {
    return ResearchProject(
      projectId: id,
      ownerId: (map['ownerId'] ?? '') as String,
      institutionId: map['institutionId'] as String?,
      title: (map['title'] ?? '') as String,
      researchArea: (map['researchArea'] ?? '') as String,
      category: (map['category'] ?? '') as String,
      abstract: (map['abstract'] ?? '') as String,
      problemStatement: (map['problemStatement'] ?? '') as String,
      objectives: (map['objectives'] ?? '') as String,
      proposedSolution: (map['proposedSolution'] ?? '') as String,
      keywords: List<String>.from((map['keywords'] ?? const []) as List),
      status: (map['status'] ?? 'draft') as String,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
        'ownerId': ownerId,
        'institutionId': institutionId,
        'title': title,
        'researchArea': researchArea,
        'category': category,
        'abstract': abstract,
        'problemStatement': problemStatement,
        'objectives': objectives,
        'proposedSolution': proposedSolution,
        'keywords': keywords,
        'status': status,
        'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };
}
