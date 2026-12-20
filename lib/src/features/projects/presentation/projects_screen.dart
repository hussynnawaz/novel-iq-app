import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../models/research_project.dart';

class ProjectsScreen extends ConsumerStatefulWidget {
  const ProjectsScreen({super.key});
  @override
  ConsumerState<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends ConsumerState<ProjectsScreen> {
  String _query = '';
  String _status = 'All';
  final _statuses = const ['All', 'draft', 'active', 'archived'];

  @override
  Widget build(BuildContext context) {
    final projectsAsync = ref.watch(projectsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Projects'), actions: [
        IconButton(onPressed: () => context.push('/app/projects/new'), icon: const Icon(Icons.add_rounded), tooltip: 'New project'),
      ]),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: TextField(
            onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            decoration: const InputDecoration(hintText: 'Search projects...', prefixIcon: Icon(Icons.search_rounded)),
          ),
        ),
        SizedBox(
          height: 52,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            scrollDirection: Axis.horizontal,
            itemBuilder: (c, i) {
              final s = _statuses[i];
              final selected = s == _status;
              return ChoiceChip(label: Text(s == 'All' ? 'All' : s[0].toUpperCase() + s.substring(1)), selected: selected, onSelected: (_) => setState(() => _status = s));
            },
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemCount: _statuses.length,
          ),
        ),
        Expanded(
          child: projectsAsync.when(
            data: (items) {
              var list = items.where((p) {
                final matchesQuery = _query.isEmpty || p.title.toLowerCase().contains(_query) || p.researchArea.toLowerCase().contains(_query) || p.category.toLowerCase().contains(_query);
                final matchesStatus = _status == 'All' || p.status == _status;
                return matchesQuery && matchesStatus;
              }).toList();
              if (list.isEmpty) {
                return EmptyState(icon: Icons.folder_open_outlined, title: 'No projects found', message: _query.isNotEmpty || _status != 'All' ? 'Try adjusting your search or filters.' : 'Create a research project to organise documents, analyses, and reports.', actionLabel: 'Create project', onAction: () => context.push('/app/projects/new'));
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, i) => _ProjectCard(project: list[i]),
              );
            },
            loading: () => const LoadingBlock(message: 'Loading projects...'),
            error: (e, _) => Center(child: Padding(padding: const EdgeInsets.all(24), child: Text('Could not load projects. Please check your connection.\n\n$e', textAlign: TextAlign.center))),
          ),
        ),
      ]),
      floatingActionButton: FloatingActionButton.extended(onPressed: () => context.push('/app/projects/new'), icon: const Icon(Icons.add_rounded), label: const Text('New project')),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard({required this.project});
  final ResearchProject project;
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: () => context.push('/app/projects/${project.projectId}'),
      borderRadius: BorderRadius.circular(16),
      child: Ink(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Theme.of(context).cardTheme.color, borderRadius: BorderRadius.circular(16), border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(project.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16))),
            StatusBadge(label: project.status),
          ]),
          const SizedBox(height: 8),
          Text(project.researchArea.isNotEmpty ? project.researchArea : 'Research area not specified', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 12)),
          const SizedBox(height: 8),
          Text(project.abstract.isNotEmpty ? project.abstract : 'No abstract yet. Open the project to add research details.', maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: isDark ? AppColors.textLightMuted : AppColors.textMuted, height: 1.45)),
          const SizedBox(height: 12),
          Wrap(spacing: 6, runSpacing: 6, children: [
            if (project.category.isNotEmpty) _MetaChip(icon: Icons.category_outlined, label: project.category),
            _MetaChip(icon: Icons.schedule_rounded, label: _fmt(project.updatedAt ?? project.createdAt)),
          ]),
        ]),
      ),
    );
  }
  static String _fmt(DateTime? d) {
    if (d == null) return 'Just now';
    return '${d.day}/${d.month}/${d.year}';
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});
  final IconData icon; final String label;
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(color: isDark ? AppColors.surfaceDark2 : AppColors.surfaceLight2, borderRadius: BorderRadius.circular(999)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(icon, size: 13, color: isDark ? AppColors.textLightMuted : AppColors.textMuted), const SizedBox(width: 4), Text(label, style: TextStyle(fontSize: 11, color: isDark ? AppColors.textLightMuted : AppColors.textMuted))]),
    );
  }
}
