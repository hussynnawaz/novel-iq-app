import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/analysis_models.dart';
import '../../models/research_project.dart';
import '../../models/research_document.dart';
import '../firebase/db_service.dart';

/// Abstraction for the future Novel IQ AI backend (e.g. Python FastAPI).
/// No AI provider keys are stored in the client.
abstract class AiAnalysisService {
  Future<String> submitResearchAnalysis({
    required ResearchProject project,
    required ResearchDocument document,
    required String ownerId,
    String? additionalContext,
    List<String>? keywords,
  });
}

/// Demo provider: creates real Firestore records and simulates a processing timeline.
/// Results are explicitly labeled as demo/preliminary and are NOT real AI analysis.
class DemoAiAnalysisService implements AiAnalysisService {
  DemoAiAnalysisService(this._dbService, FirebaseFirestore firestore);
  final DbService _dbService;

  @override
  Future<String> submitResearchAnalysis({
    required ResearchProject project,
    required ResearchDocument document,
    required String ownerId,
    String? additionalContext,
    List<String>? keywords,
  }) async {
    final record = AnalysisRecord(
      analysisId: '',
      ownerId: ownerId,
      projectId: project.projectId,
      documentId: document.documentId,
      projectTitle: project.title,
      documentTitle: document.title,
      status: 'queued',
      summary: '',
      isDemo: true,
    );
    final id = await _dbService.createAnalysis(record);
    await _dbService.createNotification(AppNotification(
      notificationId: '',
      userId: ownerId,
      title: 'Analysis submitted',
      message: '"${project.title}" was queued for preliminary analysis (demo mode).',
      type: 'analysis_started',
      read: false,
      route: '/app/analyses/$id',
    ));
    // Simulate staged processing. Runs async; updates Firestore so UI reflects status.
    unawaited(_runDemoPipeline(id: id, ownerId: ownerId, project: project, document: document, additionalContext: additionalContext));
    return id;
  }

  Future<void> _runDemoPipeline({
    required String id,
    required String ownerId,
    required ResearchProject project,
    required ResearchDocument document,
    String? additionalContext,
  }) async {
    const steps = ['queued', 'extracting', 'analysing', 'comparing', 'completed'];
    try {
      for (final step in steps) {
        if (step == 'queued') {
          await Future.delayed(const Duration(seconds: 2));
          continue;
        }
        if (step == 'completed') {
          await Future.delayed(const Duration(seconds: 2));
          final result = _buildDemoResult(project, additionalContext);
          await _dbService.updateAnalysis(id, {
            'status': 'completed',
            'preliminaryNoveltyScore': result.score,
            'summary': result.summary,
            'technicalContributions': result.contributions,
            'identifiedProblem': result.problem,
            'proposedSolution': result.solution,
            'limitations': result.limitations,
            'recommendedNextSteps': result.nextSteps,
            'isDemo': true,
            'completedAt': FieldValue.serverTimestamp(),
          });
          await _dbService.createReport(ReportRecord(
            reportId: '',
            analysisId: id,
            ownerId: ownerId,
            projectId: project.projectId,
            title: 'Preliminary Invention Assessment — ${project.title}',
            projectTitle: project.title,
            status: 'generated',
            preliminaryNoveltyScore: result.score,
            summary: result.summary,
          ));
          await _dbService.createNotification(AppNotification(
            notificationId: '',
            userId: ownerId,
            title: 'Analysis completed (demo)',
            message: 'Preliminary assessment for "${project.title}" is ready. Review the results and limitations.',
            type: 'analysis_completed',
            read: false,
            route: '/app/analyses/$id',
          ));
          return;
        }
        await _dbService.updateAnalysis(id, {'status': step});
        await Future.delayed(const Duration(seconds: 3));
      }
    } catch (_) {
      await _dbService.updateAnalysis(id, {'status': 'failed'});
      await _dbService.createNotification(AppNotification(
        notificationId: '',
        userId: ownerId,
        title: 'Analysis failed',
        message: 'The demo analysis for "${project.title}" could not be completed. You can try again.',
        type: 'analysis_failed',
        read: false,
        route: '/app/analyses/$id',
      ));
    }
  }

  _DemoResult _buildDemoResult(ResearchProject project, String? additionalContext) {
    final area = project.researchArea.isNotEmpty ? project.researchArea : 'the stated research domain';
    final problem = project.problemStatement.isNotEmpty
        ? project.problemStatement
        : 'The submitted work addresses a domain problem described in the project abstract; a connected AI backend is required to extract the precise problem statement from the full document.';
    final solution = project.proposedSolution.isNotEmpty
        ? project.proposedSolution
        : 'The project proposes a technical approach described in the submission. A connected AI backend is required to validate and compare the proposed mechanism against prior art.';
    final contributions = <String>[
      'A domain-specific framing of the research problem within $area.',
      if (project.objectives.isNotEmpty) 'Defined research objectives that can be mapped to verifiable technical claims.',
      'A proposed solution workflow that can be compared against prior art for overlapping technical features.',
      'Documented research context suitable for structured invention assessment once the AI backend is connected.',
    ];
    final summary =
        'Demo preliminary assessment for "${project.title}". Based on the project metadata provided, the submission appears to contain potentially distinctive framing and implementation choices in $area. '
        'This is a DEMONSTRATION result generated without an AI backend. It does not constitute a patentability opinion, prior-art search, or legal advice. '
        'Connect the Novel IQ AI service to generate evidence-based feature extraction, semantic prior-art retrieval, and claim-level comparison.';
    return _DemoResult(
      score: 68.0,
      summary: summary,
      problem: problem,
      solution: solution,
      contributions: contributions,
      limitations: const [
        'No real AI document parsing or OCR was performed on the uploaded file.',
        'No live patent database or scholarly index was searched.',
        'The score is a placeholder indicator for UI demonstration only, not a novelty determination.',
        'A qualified patent professional must be consulted before any filing decision.',
      ],
      nextSteps: const [
        'Connect the Novel IQ AI backend (FastAPI) to enable real document analysis.',
        'Run a professional prior-art search across patent and non-patent literature.',
        'Refine the technical contribution statements into concrete, testable claims.',
        'Consult a registered patent attorney or IP office before filing.',
      ],
    );
  }
}

class _DemoResult {
  final double score;
  final String summary;
  final String problem;
  final String solution;
  final List<String> contributions;
  final List<String> limitations;
  final List<String> nextSteps;
  _DemoResult({required this.score, required this.summary, required this.problem, required this.solution, required this.contributions, required this.limitations, required this.nextSteps});
}

class DemoPatentCatalog {
  static final List<PatentRecord> items = [
    PatentRecord(
      patentId: 'demo-us-2023-0145621',
      publicationNumber: 'US 2023/0145621 A1',
      title: 'System and Method for Semantic Prior Art Retrieval Using Neural Embeddings',
      abstract: 'A system that generates vector embeddings from technical documents and retrieves semantically similar patent publications using approximate nearest neighbor search, with ranked relevance scoring and claim-level comparison support.',
      inventors: const ['A. Morgan', 'S. Patel'],
      assignee: 'Example Research Analytics Inc.',
      publicationDate: '2023-05-11',
      jurisdiction: 'United States',
      sourceURL: 'https://patents.google.com/',
      relevanceScore: 0.78,
      matchedFeatures: const ['Semantic embedding of research text', 'Prior-art ranking', 'Similarity scoring'],
      isDemo: true,
    ),
    PatentRecord(
      patentId: 'demo-wo-2022-198044',
      publicationNumber: 'WO 2022/198044 A1',
      title: 'Automated Technical Feature Extraction from Scientific Documents',
      abstract: 'Methods for identifying problem statements, technical contributions, and proposed solutions from scientific manuscripts using natural language processing and structured information extraction.',
      inventors: const ['L. Chen', 'R. Alvarez'],
      assignee: 'Global IP Systems Ltd.',
      publicationDate: '2022-09-22',
      jurisdiction: 'WIPO',
      sourceURL: 'https://patents.google.com/',
      relevanceScore: 0.71,
      matchedFeatures: const ['Technical feature extraction', 'Research problem identification'],
      isDemo: true,
    ),
    PatentRecord(
      patentId: 'demo-ep-4123456',
      publicationNumber: 'EP 4123456 A1',
      title: 'Decision Support for Patent Novelty Assessment',
      abstract: 'A decision-support platform that compares invention disclosures against indexed prior art and generates an explainable novelty indicator with evidence traces for human review.',
      inventors: const ['M. Fischer'],
      assignee: 'Innovatech GmbH',
      publicationDate: '2024-01-17',
      jurisdiction: 'European Patent Office',
      sourceURL: 'https://patents.google.com/',
      relevanceScore: 0.66,
      matchedFeatures: const ['Novelty indicator', 'Explainable evidence', 'Human review workflow'],
      isDemo: true,
    ),
    PatentRecord(
      patentId: 'demo-us-2021-0327789',
      publicationNumber: 'US 2021/0327789 A1',
      title: 'Document Intake and OCR Pipeline for Intellectual Property Analysis',
      abstract: 'An ingestion pipeline that accepts PDF and office documents, performs OCR when needed, normalizes sections, and prepares text for downstream machine learning analysis.',
      inventors: const ['J. Park', 'D. Okafor'],
      assignee: 'DocIntel Labs',
      publicationDate: '2021-10-21',
      jurisdiction: 'United States',
      sourceURL: 'https://patents.google.com/',
      relevanceScore: 0.59,
      matchedFeatures: const ['Document ingestion', 'OCR pipeline', 'Section normalization'],
      isDemo: true,
    ),
  ];
}




