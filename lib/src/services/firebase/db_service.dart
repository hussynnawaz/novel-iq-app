import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/research_project.dart';
import '../../models/research_document.dart';
import '../../models/analysis_models.dart';
import 'cloudinary_service.dart';

class DbService {
  DbService(this._db, this._cloudinary);
  final FirebaseFirestore _db;
  final CloudinaryService _cloudinary;

  CollectionReference<Map<String, dynamic>> get _projects => _db.collection('projects');
  CollectionReference<Map<String, dynamic>> get _documents => _db.collection('documents');
  CollectionReference<Map<String, dynamic>> get _analyses => _db.collection('analyses');
  CollectionReference<Map<String, dynamic>> get _notifications => _db.collection('notifications');
  CollectionReference<Map<String, dynamic>> get _reports => _db.collection('reports');

  Stream<List<ResearchProject>> watchProjects(String ownerId) {
    return _projects.where('ownerId', isEqualTo: ownerId).snapshots().map((s) {
      final list = s.docs.map((d) => ResearchProject.fromMap(d.data(), d.id)).toList();
      list.sort((a, b) => (b.updatedAt ?? b.createdAt ?? DateTime(0)).compareTo(a.updatedAt ?? a.createdAt ?? DateTime(0)));
      return list;
    });
  }

  Future<ResearchProject?> getProject(String id) async {
    final doc = await _projects.doc(id).get();
    if (!doc.exists || doc.data() == null) return null;
    return ResearchProject.fromMap(doc.data()!, doc.id);
  }

  Future<String> createProject(ResearchProject project) async {
    final ref = _projects.doc();
    await ref.set({...project.toMap(), 'createdAt': FieldValue.serverTimestamp(), 'updatedAt': FieldValue.serverTimestamp()});
    return ref.id;
  }

  Future<void> updateProject(String id, Map<String, dynamic> data) async {
    data['updatedAt'] = FieldValue.serverTimestamp();
    await _projects.doc(id).update(data);
  }

  Future<void> deleteProject(String id, String ownerId) async {
    final docs = await _documents.where('projectId', isEqualTo: id).where('ownerId', isEqualTo: ownerId).get();
    for (final d in docs.docs) {
      await d.reference.delete();
    }
    final analyses = await _analyses.where('projectId', isEqualTo: id).where('ownerId', isEqualTo: ownerId).get();
    for (final a in analyses.docs) { await a.reference.delete(); }
    await _projects.doc(id).delete();
  }

  Stream<List<ResearchDocument>> watchDocumentsForOwner(String ownerId, {String? projectId}) {
    Query<Map<String, dynamic>> q = _documents.where('ownerId', isEqualTo: ownerId);
    if (projectId != null) q = q.where('projectId', isEqualTo: projectId);
    return q.snapshots().map((s) {
      final list = s.docs.map((d) => ResearchDocument.fromMap(d.data(), d.id)).toList();
      list.sort((a, b) => (b.uploadedAt ?? DateTime(0)).compareTo(a.uploadedAt ?? DateTime(0)));
      return list;
    });
  }

  Future<String> createDocumentRecord(ResearchDocument doc) async {
    final ref = _documents.doc();
    await ref.set({...doc.toMap(), 'uploadedAt': FieldValue.serverTimestamp()});
    return ref.id;
  }

  Future<void> updateDocument(String id, Map<String, dynamic> data) => _documents.doc(id).update(data);

  Future<void> deleteDocument(ResearchDocument doc) async {
    // Cloudinary deletion requires API secret/signature (server-side). We remove metadata from Firestore.
    await _documents.doc(doc.documentId).delete();
  }

  Future<({String storagePath, String downloadURL})> uploadDocumentFile({
    required String ownerId,
    required String projectId,
    required File file,
    required String fileName,
    required void Function(double progress) onProgress,
  }) async {
    final safeName = fileName.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    final folder = 'noveliq/users/$ownerId/projects/$projectId';
    final res = await _cloudinary.uploadFile(file: file, fileName: safeName, folder: folder, onProgress: onProgress);
    // storagePath stores Cloudinary public id; downloadURL stores secure URL.
    return (storagePath: res.publicId, downloadURL: res.secureUrl);
  }

  Stream<List<AnalysisRecord>> watchAnalyses(String ownerId) {
    return _analyses.where('ownerId', isEqualTo: ownerId).snapshots().map((s) {
      final list = s.docs.map((d) => AnalysisRecord.fromMap(d.data(), d.id)).toList();
      list.sort((a, b) => (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)));
      return list;
    });
  }

  Stream<AnalysisRecord?> watchAnalysis(String id) {
    return _analyses.doc(id).snapshots().map((d) => d.exists && d.data() != null ? AnalysisRecord.fromMap(d.data()!, d.id) : null);
  }

  Future<String> createAnalysis(AnalysisRecord record) async {
    final ref = _analyses.doc();
    await ref.set({...record.toMap(), 'createdAt': FieldValue.serverTimestamp()});
    return ref.id;
  }

  Future<void> updateAnalysis(String id, Map<String, dynamic> data) => _analyses.doc(id).update(data);
  Future<AnalysisRecord?> getAnalysis(String id) async {
    final d = await _analyses.doc(id).get();
    if (!d.exists || d.data() == null) return null;
    return AnalysisRecord.fromMap(d.data()!, d.id);
  }

  Stream<List<ReportRecord>> watchReports(String ownerId) {
    return _reports.where('ownerId', isEqualTo: ownerId).snapshots().map((s) {
      final list = s.docs.map((d) => ReportRecord.fromMap(d.data(), d.id)).toList();
      list.sort((a, b) => (b.generatedAt ?? DateTime(0)).compareTo(a.generatedAt ?? DateTime(0)));
      return list;
    });
  }

  Future<String> createReport(ReportRecord report) async {
    final ref = _reports.doc();
    await ref.set({...report.toMap(), 'generatedAt': FieldValue.serverTimestamp()});
    return ref.id;
  }

  Stream<List<AppNotification>> watchNotifications(String userId) {
    return _notifications.where('userId', isEqualTo: userId).limit(100).snapshots().map((s) {
      final list = s.docs.map((d) => AppNotification.fromMap(d.data(), d.id)).toList();
      list.sort((a, b) => (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)));
      return list;
    });
  }

  Future<void> createNotification(AppNotification n) async {
    await _notifications.add({...n.toMap(), 'createdAt': FieldValue.serverTimestamp()});
  }

  Future<void> markNotificationRead(String id) => _notifications.doc(id).update({'read': true});
  Future<void> markAllNotificationsRead(String userId) async {
    final snap = await _notifications.where('userId', isEqualTo: userId).where('read', isEqualTo: false).get();
    final batch = _db.batch();
    for (final d in snap.docs) { batch.update(d.reference, {'read': true}); }
    await batch.commit();
  }
}

