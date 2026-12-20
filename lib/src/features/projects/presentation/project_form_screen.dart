import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/providers.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../models/research_project.dart';

class ProjectFormScreen extends ConsumerStatefulWidget {
  const ProjectFormScreen({super.key, this.projectId});
  final String? projectId;
  @override
  ConsumerState<ProjectFormScreen> createState() => _ProjectFormScreenState();
}

class _ProjectFormScreenState extends ConsumerState<ProjectFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _area = TextEditingController();
  final _category = TextEditingController();
  final _abstract = TextEditingController();
  final _problem = TextEditingController();
  final _objectives = TextEditingController();
  final _solution = TextEditingController();
  final _keywords = TextEditingController();
  String _status = 'active';
  bool _loading = false;
  bool _loaded = false;

  bool get isEdit => widget.projectId != null;

  @override
  void dispose() { _title.dispose(); _area.dispose(); _category.dispose(); _abstract.dispose(); _problem.dispose(); _objectives.dispose(); _solution.dispose(); _keywords.dispose(); super.dispose(); }

  Future<void> _loadIfEdit() async {
    if (!isEdit || _loaded) return;
    final p = await ref.read(dbServiceProvider).getProject(widget.projectId!);
    if (p != null && mounted) {
      _title.text = p.title; _area.text = p.researchArea; _category.text = p.category; _abstract.text = p.abstract;
      _problem.text = p.problemStatement; _objectives.text = p.objectives; _solution.text = p.proposedSolution;
      _keywords.text = p.keywords.join(', '); _status = p.status;
    }
    _loaded = true;
    if (mounted) setState(() {});
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final uid = ref.read(authStateProvider).valueOrNull?.uid;
    if (uid == null) return;
    setState(() => _loading = true);
    final keywords = _keywords.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    try {
      if (isEdit) {
        await ref.read(dbServiceProvider).updateProject(widget.projectId!, {
          'title': _title.text.trim(),
          'researchArea': _area.text.trim(),
          'category': _category.text.trim(),
          'abstract': _abstract.text.trim(),
          'problemStatement': _problem.text.trim(),
          'objectives': _objectives.text.trim(),
          'proposedSolution': _solution.text.trim(),
          'keywords': keywords,
          'status': _status,
        });
      } else {
        await ref.read(dbServiceProvider).createProject(ResearchProject(
          projectId: '', ownerId: uid, title: _title.text.trim(), researchArea: _area.text.trim(), category: _category.text.trim(),
          abstract: _abstract.text.trim(), problemStatement: _problem.text.trim(), objectives: _objectives.text.trim(), proposedSolution: _solution.text.trim(),
          keywords: keywords, status: _status,
        ));
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(isEdit ? 'Project updated.' : 'Project created.')));
        context.pop();
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not save project. Please try again.')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isEdit && !_loaded) { _loadIfEdit(); }
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit project' : 'New project')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              AppTextField(controller: _title, label: 'Project title *', prefixIcon: Icons.title_rounded, validator: (v) => (v == null || v.trim().isEmpty) ? 'Project title is required' : null),
              const SizedBox(height: 14),
              AppTextField(controller: _area, label: 'Research area *', hint: 'e.g. Biomedical Engineering', prefixIcon: Icons.science_outlined, validator: (v) => (v == null || v.trim().isEmpty) ? 'Research area is required' : null),
              const SizedBox(height: 14),
              AppTextField(controller: _category, label: 'Category', hint: 'e.g. Artificial Intelligence, HealthTech', prefixIcon: Icons.category_outlined),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(value: _status, decoration: const InputDecoration(labelText: 'Status', prefixIcon: Icon(Icons.flag_outlined)), items: const [
                DropdownMenuItem(value: 'draft', child: Text('Draft')),
                DropdownMenuItem(value: 'active', child: Text('Active')),
                DropdownMenuItem(value: 'archived', child: Text('Archived')),
              ], onChanged: (v) => setState(() => _status = v ?? 'active')),
              const SizedBox(height: 14),
              AppTextField(controller: _abstract, label: 'Abstract *', hint: 'Summarise your research...', maxLines: 5, minLines: 3, validator: (v) => (v == null || v.trim().length < 20) ? 'Please provide a short abstract (at least 20 characters)' : null),
              const SizedBox(height: 14),
              AppTextField(controller: _problem, label: 'Problem statement', maxLines: 4, minLines: 2),
              const SizedBox(height: 14),
              AppTextField(controller: _objectives, label: 'Research objectives', maxLines: 4, minLines: 2),
              const SizedBox(height: 14),
              AppTextField(controller: _solution, label: 'Proposed solution / approach', maxLines: 4, minLines: 2),
              const SizedBox(height: 14),
              AppTextField(controller: _keywords, label: 'Keywords (comma separated)', hint: 'e.g. machine learning, diagnostics, sensor'),
              const SizedBox(height: 24),
              PrimaryButton(label: isEdit ? 'Save changes' : 'Create project', loading: _loading, onPressed: _save, icon: Icons.save_outlined),
              const SizedBox(height: 16),
            ]),
          ),
        ),
      ),
    );
  }
}

