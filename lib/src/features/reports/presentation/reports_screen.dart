import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/common_widgets.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reports = ref.watch(reportsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Reports')),
      body: reports.when(
        data: (items) {
          if (items.isEmpty) return const EmptyState(icon: Icons.description_outlined, title: 'No reports yet', message: 'When an analysis completes, a preliminary invention assessment report will appear here.');
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final r = items[i];
              final isDark = Theme.of(context).brightness == Brightness.dark;
              return InkWell(
                onTap: () => context.push('/app/reports/${r.reportId}'),
                borderRadius: BorderRadius.circular(14),
                child: Ink(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Theme.of(context).cardTheme.color, borderRadius: BorderRadius.circular(14), border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight)),
                  child: Row(children: [
                    Container(width: 44, height: 44, decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.description_outlined, color: AppColors.primary)),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(r.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text(r.projectTitle, style: TextStyle(fontSize: 12, color: isDark ? AppColors.textLightMuted : AppColors.textMuted)),
                      const SizedBox(height: 6),
                      Row(children: [StatusBadge(label: r.status), const SizedBox(width: 8), if (r.preliminaryNoveltyScore != null) StatusBadge(label: 'Score ${r.preliminaryNoveltyScore!.toStringAsFixed(0)}', color: AppColors.secondary)]),
                    ])),
                    const Icon(Icons.chevron_right_rounded),
                  ]),
                ),
              );
            },
          );
        },
        loading: () => const LoadingBlock(message: 'Loading reports...'),
        error: (e, _) => Center(child: Text('Could not load reports. $e')),
      ),
    );
  }
}
