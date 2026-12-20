import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/common_widgets.dart';

class AnalysisSubmissionScreen extends ConsumerStatefulWidget {
  const AnalysisSubmissionScreen({super.key, this.prefillProjectId});
  final String? prefillProjectId;
  @override
  ConsumerState<AnalysisSubmissionScreen> createState() => _AnalysisSubmissionScreenState();
}

class _AnalysisSubmissionScreenState extends ConsumerState<AnalysisSubmissionScreen> {
  String? _projectId;
  String? _documentId;
  final _contextCtrl = TextEditingController();
  final _keywordsCtrl = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() { _contextCtrl.dispose(); _keywordsCtrl.dispose(); super.dispose(); }

  Future<void> _submit() async {
    final uid = ref.read(authStateProvider).valueOrNull?.uid;
    final projects = ref.read(projectsProvider).valueOrNull ?? [];
    final docs = ref.read(documentsProvider(_projectId)).valueOrNull ?? [];
    if (uid == null) return;
    if (_projectId == null) { _msg('Select a project.'); return; }
    if (_documentId == null) { _msg('Select a document to analyse.'); return; }
    final project = projects.firstWhere((p) => p.projectId == _projectId);
    final doc = docs.firstWhere((d) => d.documentId == _documentId);
    setState(() => _submitting = true);
    try {
      final id = await ref.read(aiServiceProvider).submitResearchAnalysis(
        project: project, document: doc, ownerId: uid,
        additionalContext: _contextCtrl.text.trim(),
        keywords: _keywordsCtrl.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Analysis submitted (demo mode).')));
        context.go('/app/analyses/$id');
      }
    } catch (e) {
      _msg('Could not submit analysis. Please try again.');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _msg(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  @override
  Widget build(BuildContext context) {
    final projects = ref.watch(projectsProvider).valueOrNull ?? [];
    _projectId ??= widget.prefillProjectId ?? (projects.isNotEmpty ? projects.first.projectId : null);
    final docs = ref.watch(documentsProvider(_projectId)).valueOrNull ?? [];
    if (_documentId != null && !docs.any((d) => d.documentId == _documentId)) _documentId = null;

    return Scaffold(
      appBar: AppBar(title: const Text('New analysis')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const InfoBanner(message: 'Novel IQ will analyse your research document to extract technical contributions, identify similar prior art, and generate a preliminary novelty assessment. This MVP runs in DEMO mode (no live AI backend connected). Results are illustrative and not legal advice.', icon: Icons.auto_awesome_outlined, color: AppColors.info),
          const SizedBox(height: 20),
          DropdownButtonFormField<String>(
            value: _projectId,
            decoration: const InputDecoration(labelText: 'Research project *', prefixIcon: Icon(Icons.folder_outlined)),
            items: projects.map((p) => DropdownMenuItem(value: p.projectId, child: Text(p.title, overflow: TextOverflow.ellipsis))).toList(),
            onChanged: (v) => setState(() { _projectId = v; _documentId = null; }),
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            value: _documentId,
            decoration: const InputDecoration(labelText: 'Document to analyse *', prefixIcon: Icon(Icons.description_outlined)),
            items: docs.map((d) => DropdownMenuItem(value: d.documentId, child: Text(d.title, overflow: TextOverflow.ellipsis))).toList(),
            onChanged: (v) => setState(() => _documentId = v),
          ),
          if (_projectId != null && docs.isEmpty) Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text('No documents in this project. Upload one first.', style: TextStyle(color: AppColors.warning, fontSize: 12)),
          ),
          const SizedBox(height: 14),
          TextField(controller: _contextCtrl, maxLines: 4, minLines: 2, decoration: const InputDecoration(labelText: 'Additional context (optional)', hintText: 'Describe the key contribution or what to focus on...')),
          const SizedBox(height: 14),
          TextField(controller: _keywordsCtrl, decoration: const InputDecoration(labelText: 'Keywords (optional)', hintText: 'comma separated')),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Theme.of(context).cardTheme.color, borderRadius: BorderRadius.circular(14), border: Border.all(color: Theme.of(context).brightness == Brightness.dark ? AppColors.borderDark : AppColors.borderLight)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
              Text('What happens next', style: TextStyle(fontWeight: FontWeight.w700)),
              SizedBox(height: 10),
              _StepRow('1. Document received and queued'),
              _StepRow('2. Text extraction / OCR (backend)'),
              _StepRow('3. Technical feature identification'),
              _StepRow('4. Prior-art discovery & comparison'),
              _StepRow('5. Preliminary novelty assessment & report'),
            ]),
          ),
          const SizedBox(height: 24),
          PrimaryButton(label: 'Submit for analysis', loading: _submitting, onPressed: projects.isEmpty ? null : _submit, icon: Icons.auto_awesome_rounded),
          if (projects.isEmpty) Padding(padding: const EdgeInsets.only(top: 10), child: Text('You need at least one project before submitting an analysis.', style: TextStyle(color: AppColors.textMuted, fontSize: 12))),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(children: [const Icon(Icons.check_circle_outline, size: 16, color: AppColors.primary), const SizedBox(width: 8), Expanded(child: Text(text, style: const TextStyle(fontSize: 13, height: 1.4)))]),
  );
}
