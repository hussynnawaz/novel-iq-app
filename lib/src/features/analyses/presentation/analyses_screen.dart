import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/common_widgets.dart';

class AnalysesScreen extends ConsumerWidget {
  const AnalysesScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analyses = ref.watch(analysesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Analyses'), actions: [IconButton(onPressed: () => context.push('/app/analyses/new'), icon: const Icon(Icons.add_rounded))]),
      body: analyses.when(
        data: (items) {
          if (items.isEmpty) return EmptyState(icon: Icons.analytics_outlined, title: 'No analyses yet', message: 'Submit a research project and document to generate a preliminary novelty assessment (demo mode until the AI backend is connected).', actionLabel: 'New analysis', onAction: () => context.push('/app/analyses/new'));
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final a = items[i];
              final isDark = Theme.of(context).brightness == Brightness.dark;
              return InkWell(
                onTap: () => context.push('/app/analyses/${a.analysisId}'),
                borderRadius: BorderRadius.circular(14),
                child: Ink(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: Theme.of(context).cardTheme.color, borderRadius: BorderRadius.circular(14), border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight)),
                  child: Row(children: [
                    Container(width: 44, height: 44, decoration: BoxDecoration(color: AppColors.secondary.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.analytics_outlined, color: AppColors.secondary)),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(a.projectTitle.isNotEmpty ? a.projectTitle : 'Analysis', style: const TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text(a.documentTitle.isNotEmpty ? a.documentTitle : 'No document title', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: isDark ? AppColors.textLightMuted : AppColors.textMuted)),
                      const SizedBox(height: 6),
                      Row(children: [StatusBadge(label: a.status), if (a.isDemo) const SizedBox(width: 8), if (a.isDemo) const StatusBadge(label: 'Demo', color: AppColors.info)]),
                    ])),
                    const Icon(Icons.chevron_right_rounded),
                  ]),
                ),
              );
            },
          );
        },
        loading: () => const LoadingBlock(message: 'Loading analyses...'),
        error: (e, _) => Center(child: Text('Could not load analyses. $e')),
      ),
      floatingActionButton: FloatingActionButton.extended(onPressed: () => context.push('/app/analyses/new'), icon: const Icon(Icons.add_rounded), label: const Text('New analysis')),
    );
  }
}
