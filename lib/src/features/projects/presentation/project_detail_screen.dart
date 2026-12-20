import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../models/research_project.dart';

class ProjectDetailScreen extends ConsumerWidget {
  const ProjectDetailScreen({super.key, required this.projectId});
  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projects = ref.watch(projectsProvider).valueOrNull ?? [];
    final project = projects.where((p) => p.projectId == projectId).cast<ResearchProject?>().firstWhere((p) => true, orElse: () => null);
    final docs = ref.watch(documentsProvider(projectId)).valueOrNull ?? [];
    final analyses = (ref.watch(analysesProvider).valueOrNull ?? []).where((a) => a.projectId == projectId).toList();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (project == null) {
      return Scaffold(appBar: AppBar(), body: const LoadingBlock(message: 'Loading project...'));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Project'),
        actions: [
          IconButton(icon: const Icon(Icons.edit_outlined), tooltip: 'Edit', onPressed: () => context.push('/app/projects/$projectId/edit')),
          PopupMenuButton<String>(
            onSelected: (v) async {
              if (v == 'delete') {
                final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
                  title: const Text('Delete project?'),
                  content: const Text('This will delete the project and its document metadata. This action cannot be undone.'),
                  actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')), FilledButton(style: FilledButton.styleFrom(backgroundColor: AppColors.danger), onPressed: () => Navigator.pop(c, true), child: const Text('Delete'))],
                ));
                if (ok == true) {
                  final uid = ref.read(authStateProvider).valueOrNull?.uid;
                  if (uid != null) {
                    await ref.read(dbServiceProvider).deleteProject(projectId, uid);
                    if (context.mounted) { context.pop(); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Project deleted.'))); }
                  }
                }
              }
            },
            itemBuilder: (c) => const [PopupMenuItem(value: 'delete', child: Text('Delete project'))],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: Text(project.title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800))),
            const SizedBox(width: 8),
            StatusBadge(label: project.status),
          ]),
          const SizedBox(height: 8),
          Text(project.researchArea.isNotEmpty ? project.researchArea : 'Research area not specified', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
          const SizedBox(height: 16),
          Wrap(spacing: 8, runSpacing: 8, children: [
            OutlinedButton.icon(onPressed: () => context.push('/app/documents?projectId=$projectId'), icon: const Icon(Icons.upload_file_outlined, size: 18), label: const Text('Documents')),
            OutlinedButton.icon(onPressed: () => context.push('/app/analyses/new?projectId=$projectId'), icon: const Icon(Icons.analytics_outlined, size: 18), label: const Text('Analyse')),
          ]),
          const SizedBox(height: 20),
          _Section(title: 'Abstract', child: Text(project.abstract.isNotEmpty ? project.abstract : 'No abstract provided.', style: TextStyle(height: 1.6, color: isDark ? AppColors.textLightMuted : AppColors.textMuted))),
          _Section(title: 'Problem statement', child: Text(project.problemStatement.isNotEmpty ? project.problemStatement : 'Not provided.', style: TextStyle(height: 1.6, color: isDark ? AppColors.textLightMuted : AppColors.textMuted))),
          _Section(title: 'Proposed solution', child: Text(project.proposedSolution.isNotEmpty ? project.proposedSolution : 'Not provided.', style: TextStyle(height: 1.6, color: isDark ? AppColors.textLightMuted : AppColors.textMuted))),
          _Section(title: 'Objectives', child: Text(project.objectives.isNotEmpty ? project.objectives : 'Not provided.', style: TextStyle(height: 1.6, color: isDark ? AppColors.textLightMuted : AppColors.textMuted))),
          if (project.keywords.isNotEmpty) _Section(title: 'Keywords', child: Wrap(spacing: 8, runSpacing: 8, children: project.keywords.map((k) => Chip(label: Text(k))).toList())),
          _Section(
            title: 'Documents (${docs.length})',
            trailing: TextButton(onPressed: () => context.push('/app/documents?projectId=$projectId'), child: const Text('Manage')),
            child: docs.isEmpty
                ? Text('No documents uploaded yet.', style: TextStyle(color: isDark ? AppColors.textLightMuted : AppColors.textMuted))
                : Column(children: docs.take(3).map((d) => ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.description_outlined, color: AppColors.primary), title: Text(d.title, maxLines: 1, overflow: TextOverflow.ellipsis), subtitle: Text(d.status), trailing: StatusBadge(label: d.status))).toList()),
          ),
          _Section(
            title: 'Analysis history (${analyses.length})',
            trailing: TextButton(onPressed: () => context.push('/app/analyses/new?projectId=$projectId'), child: const Text('New analysis')),
            child: analyses.isEmpty
                ? Text('No analyses yet for this project.', style: TextStyle(color: isDark ? AppColors.textLightMuted : AppColors.textMuted))
                : Column(children: analyses.take(3).map((a) => ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.analytics_outlined, color: AppColors.secondary), title: Text(a.documentTitle.isNotEmpty ? a.documentTitle : 'Analysis'), subtitle: Text(a.isDemo ? 'Demo mode • ${a.status}' : a.status), trailing: const Icon(Icons.chevron_right_rounded), onTap: () => context.push('/app/analyses/${a.analysisId}'))).toList()),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child, this.trailing});
  final String title; final Widget child; final Widget? trailing;
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Theme.of(context).cardTheme.color, borderRadius: BorderRadius.circular(16), border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14))), if (trailing != null) trailing!]),
        const SizedBox(height: 10),
        child,
      ]),
    );
  }
}
