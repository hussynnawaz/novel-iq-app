import 'package:cloud_firestore/cloud_firestore.dart';

class AnalysisRecord {
  final String analysisId;
  final String ownerId;
  final String projectId;
  final String documentId;
  final String projectTitle;
  final String documentTitle;
  final String status; // queued, extracting, analysing, comparing, completed, failed
  final double? preliminaryNoveltyScore; // 0-100
  final String summary;
  final List<String> technicalContributions;
  final String identifiedProblem;
  final String proposedSolution;
  final List<String> limitations;
  final List<String> recommendedNextSteps;
  final bool isDemo;
  final DateTime? createdAt;
  final DateTime? completedAt;

  const AnalysisRecord({
    required this.analysisId,
    required this.ownerId,
    required this.projectId,
    required this.documentId,
    required this.projectTitle,
    required this.documentTitle,
    required this.status,
    this.preliminaryNoveltyScore,
    this.summary = '',
    this.technicalContributions = const [],
    this.identifiedProblem = '',
    this.proposedSolution = '',
    this.limitations = const [],
    this.recommendedNextSteps = const [],
    this.isDemo = false,
    this.createdAt,
    this.completedAt,
  });

  factory AnalysisRecord.fromMap(Map<String, dynamic> map, String id) => AnalysisRecord(
        analysisId: id,
        ownerId: (map['ownerId'] ?? '') as String,
        projectId: (map['projectId'] ?? '') as String,
        documentId: (map['documentId'] ?? '') as String,
        projectTitle: (map['projectTitle'] ?? '') as String,
        documentTitle: (map['documentTitle'] ?? '') as String,
        status: (map['status'] ?? 'queued') as String,
        preliminaryNoveltyScore: (map['preliminaryNoveltyScore'] as num?)?.toDouble(),
        summary: (map['summary'] ?? '') as String,
        technicalContributions: List<String>.from((map['technicalContributions'] ?? const []) as List),
        identifiedProblem: (map['identifiedProblem'] ?? '') as String,
        proposedSolution: (map['proposedSolution'] ?? '') as String,
        limitations: List<String>.from((map['limitations'] ?? const []) as List),
        recommendedNextSteps: List<String>.from((map['recommendedNextSteps'] ?? const []) as List),
        isDemo: (map['isDemo'] ?? false) as bool,
        createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
        completedAt: (map['completedAt'] as Timestamp?)?.toDate(),
      );

  Map<String, dynamic> toMap() => {
        'ownerId': ownerId,
        'projectId': projectId,
        'documentId': documentId,
        'projectTitle': projectTitle,
        'documentTitle': documentTitle,
        'status': status,
        'preliminaryNoveltyScore': preliminaryNoveltyScore,
        'summary': summary,
        'technicalContributions': technicalContributions,
        'identifiedProblem': identifiedProblem,
        'proposedSolution': proposedSolution,
        'limitations': limitations,
        'recommendedNextSteps': recommendedNextSteps,
        'isDemo': isDemo,
        'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
        'completedAt': completedAt != null ? Timestamp.fromDate(completedAt!) : null,
      };
}

class PatentRecord {
  final String patentId;
  final String publicationNumber;
  final String title;
  final String abstract;
  final List<String> inventors;
  final String assignee;
  final String publicationDate;
  final String jurisdiction;
  final String sourceURL;
  final double? relevanceScore;
  final List<String> matchedFeatures;
  final bool isDemo;
  const PatentRecord({
    required this.patentId,
    required this.publicationNumber,
    required this.title,
    required this.abstract,
    required this.inventors,
    required this.assignee,
    required this.publicationDate,
    required this.jurisdiction,
    required this.sourceURL,
    this.relevanceScore,
    this.matchedFeatures = const [],
    this.isDemo = true,
  });

  factory PatentRecord.fromMap(Map<String, dynamic> map, String id) => PatentRecord(
        patentId: id,
        publicationNumber: (map['publicationNumber'] ?? '') as String,
        title: (map['title'] ?? '') as String,
        abstract: (map['abstract'] ?? '') as String,
        inventors: List<String>.from((map['inventors'] ?? const []) as List),
        assignee: (map['assignee'] ?? '') as String,
        publicationDate: (map['publicationDate'] ?? '') as String,
        jurisdiction: (map['jurisdiction'] ?? '') as String,
        sourceURL: (map['sourceURL'] ?? '') as String,
        relevanceScore: (map['relevanceScore'] as num?)?.toDouble(),
        matchedFeatures: List<String>.from((map['matchedFeatures'] ?? const []) as List),
        isDemo: (map['isDemo'] ?? true) as bool,
      );

  Map<String, dynamic> toMap() => {
        'publicationNumber': publicationNumber,
        'title': title,
        'abstract': abstract,
        'inventors': inventors,
        'assignee': assignee,
        'publicationDate': publicationDate,
        'jurisdiction': jurisdiction,
        'sourceURL': sourceURL,
        'relevanceScore': relevanceScore,
        'matchedFeatures': matchedFeatures,
        'isDemo': isDemo,
      };
}

class AppNotification {
  final String notificationId;
  final String userId;
  final String title;
  final String message;
  final String type;
  final bool read;
  final DateTime? createdAt;
  final String? route;

  const AppNotification({
    required this.notificationId,
    required this.userId,
    required this.title,
    required this.message,
    required this.type,
    required this.read,
    this.createdAt,
    this.route,
  });

  factory AppNotification.fromMap(Map<String, dynamic> map, String id) => AppNotification(
        notificationId: id,
        userId: (map['userId'] ?? '') as String,
        title: (map['title'] ?? '') as String,
        message: (map['message'] ?? '') as String,
        type: (map['type'] ?? 'general') as String,
        read: (map['read'] ?? false) as bool,
        createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
        route: map['route'] as String?,
      );

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'title': title,
        'message': message,
        'type': type,
        'read': read,
        'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
        'route': route,
      };
}

class ReportRecord {
  final String reportId;
  final String analysisId;
  final String ownerId;
  final String projectId;
  final String title;
  final String projectTitle;
  final String status;
  final double? preliminaryNoveltyScore;
  final String summary;
  final DateTime? generatedAt;

  const ReportRecord({
    required this.reportId,
    required this.analysisId,
    required this.ownerId,
    required this.projectId,
    required this.title,
    required this.projectTitle,
    required this.status,
    this.preliminaryNoveltyScore,
    this.summary = '',
    this.generatedAt,
  });

  factory ReportRecord.fromMap(Map<String, dynamic> map, String id) => ReportRecord(
        reportId: id,
        analysisId: (map['analysisId'] ?? '') as String,
        ownerId: (map['ownerId'] ?? '') as String,
        projectId: (map['projectId'] ?? '') as String,
        title: (map['title'] ?? '') as String,
        projectTitle: (map['projectTitle'] ?? '') as String,
        status: (map['status'] ?? 'generated') as String,
        preliminaryNoveltyScore: (map['preliminaryNoveltyScore'] as num?)?.toDouble(),
        summary: (map['summary'] ?? '') as String,
        generatedAt: (map['generatedAt'] as Timestamp?)?.toDate(),
      );

  Map<String, dynamic> toMap() => {
        'analysisId': analysisId,
        'ownerId': ownerId,
        'projectId': projectId,
        'title': title,
        'projectTitle': projectTitle,
        'status': status,
        'preliminaryNoveltyScore': preliminaryNoveltyScore,
        'summary': summary,
        'generatedAt': generatedAt != null ? Timestamp.fromDate(generatedAt!) : FieldValue.serverTimestamp(),
      };
}
