import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../services/ai/ai_service.dart';

class AnalysisDetailScreen extends ConsumerWidget {
  const AnalysisDetailScreen({super.key, required this.analysisId});
  final String analysisId;

  static const _steps = [
    ('queued', 'Document received'),
    ('extracting', 'Text extraction / OCR'),
    ('analysing', 'Research understanding & feature identification'),
    ('comparing', 'Prior-art discovery & comparison'),
    ('completed', 'Preliminary assessment & report'),
  ];

  int _stepIndex(String status) {
    switch (status) {
      case 'queued': return 0;
      case 'extracting': return 1;
      case 'analysing': return 2;
      case 'comparing': return 3;
      case 'completed': return 4;
      case 'failed': return 2;
      default: return 0;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(analysisProvider(analysisId));
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(title: const Text('Analysis')),
      body: async.when(
        data: (a) {
          if (a == null) return const Center(child: Text('Analysis not found.'));
          final current = _stepIndex(a.status);
          final failed = a.status == 'failed';
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Row(children: [Expanded(child: Text(a.projectTitle.isNotEmpty ? a.projectTitle : 'Research Analysis', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800))), StatusBadge(label: a.status)]),
              const SizedBox(height: 6),
              Text(a.documentTitle, style: TextStyle(color: isDark ? AppColors.textLightMuted : AppColors.textMuted)),
              if (a.isDemo) ...[const SizedBox(height: 12), const InfoBanner(message: 'DEMO MODE: This result was generated without a connected AI backend. It is illustrative only and must not be treated as a patentability opinion or prior-art search result.', icon: Icons.science_outlined, color: AppColors.warning)],
              const SizedBox(height: 20),
              _Card(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Processing timeline', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                const SizedBox(height: 14),
                ...List.generate(_steps.length, (i) {
                  final done = !failed && (i < current || (a.status == 'completed' && i <= current));
                  final active = !failed && i == current && a.status != 'completed';
                  final isFail = failed && i == current;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Container(width: 24, height: 24, decoration: BoxDecoration(shape: BoxShape.circle, color: isFail ? AppColors.danger : done ? AppColors.success : active ? AppColors.primary : (isDark ? AppColors.surfaceDark2 : AppColors.surfaceLight2), border: Border.all(color: isFail ? AppColors.danger : done ? AppColors.success : active ? AppColors.primary : (isDark ? AppColors.borderDark : AppColors.borderLight))),
                        child: Icon(isFail ? Icons.close : done ? Icons.check : Icons.circle, size: 14, color: (done || active || isFail) ? Colors.white : Colors.transparent)),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(_steps[i].$2, style: TextStyle(fontWeight: active || done ? FontWeight.w600 : FontWeight.w500, color: (done || active || isFail) ? (isDark ? Colors.white : AppColors.textDark) : (isDark ? AppColors.textLightMuted : AppColors.textMuted))),
                        if (active) const Padding(padding: EdgeInsets.only(top: 4), child: Text('In progress...', style: TextStyle(fontSize: 12, color: AppColors.primary))),
                      ])),
                    ]),
                  );
                }),
              ])),
              if (a.status == 'completed') ...[
                const SizedBox(height: 14),
                _Card(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Preliminary novelty indicator', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                  const SizedBox(height: 6),
                  Text('A decision-support indicator based on available analysis signals. Not a patentability determination.', style: TextStyle(fontSize: 12, color: isDark ? AppColors.textLightMuted : AppColors.textMuted, height: 1.4)),
                  const SizedBox(height: 16),
                  Center(child: NoveltyScoreGauge(score: a.preliminaryNoveltyScore ?? 0)),
                  const SizedBox(height: 12),
                  Center(child: StatusBadge(label: (a.preliminaryNoveltyScore ?? 0) >= 70 ? 'Potentially distinctive' : ((a.preliminaryNoveltyScore ?? 0) >= 45 ? 'Moderate overlap likely' : 'High overlap likely'), color: (a.preliminaryNoveltyScore ?? 0) >= 70 ? AppColors.success : ((a.preliminaryNoveltyScore ?? 0) >= 45 ? AppColors.warning : AppColors.danger))),
                ])),
                const SizedBox(height: 14),
                _Card(child: _TextSection(title: 'Summary', body: a.summary.isNotEmpty ? a.summary : 'No summary available.')),
                if (a.identifiedProblem.isNotEmpty) ...[const SizedBox(height: 14), _Card(child: _TextSection(title: 'Identified research problem', body: a.identifiedProblem))],
                if (a.proposedSolution.isNotEmpty) ...[const SizedBox(height: 14), _Card(child: _TextSection(title: 'Proposed technical solution', body: a.proposedSolution))],
                if (a.technicalContributions.isNotEmpty) ...[const SizedBox(height: 14), _Card(child: _ListSection(title: 'Potential technical contributions', items: a.technicalContributions))],
                const SizedBox(height: 14),
                _Card(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Relevant prior art (demo)', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                  const SizedBox(height: 6),
                  Text('Sample patent references shown for demonstration. Connect the AI backend for real semantic retrieval.', style: TextStyle(fontSize: 12, color: isDark ? AppColors.textLightMuted : AppColors.textMuted, height: 1.4)),
                  const SizedBox(height: 10),
                  ...DemoPatentCatalog.items.take(3).map((p) => ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.gavel_outlined, color: AppColors.secondary), title: Text(p.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)), subtitle: Text('${p.publicationNumber} • ${p.jurisdiction}'), trailing: const Icon(Icons.chevron_right_rounded), onTap: () => context.push('/app/patents/${p.patentId}'))),
                  TextButton(onPressed: () => context.go('/app/patents'), child: const Text('View all demo patents')),
                ])),
                if (a.limitations.isNotEmpty) ...[const SizedBox(height: 14), _Card(child: _ListSection(title: 'Limitations & confidence', items: a.limitations, icon: Icons.warning_amber_rounded, iconColor: AppColors.warning))],
                if (a.recommendedNextSteps.isNotEmpty) ...[const SizedBox(height: 14), _Card(child: _ListSection(title: 'Recommended next steps', items: a.recommendedNextSteps, icon: Icons.arrow_circle_right_outlined, iconColor: AppColors.primary))],
                const SizedBox(height: 16),
                PrimaryButton(label: 'View reports', icon: Icons.description_outlined, onPressed: () => context.push('/app/reports')),
              ],
              if (failed) ...[
                const SizedBox(height: 14),
                const InfoBanner(message: 'This analysis failed. You can submit a new analysis. If the issue persists, check your connection and Firebase configuration.', icon: Icons.error_outline, color: AppColors.danger),
              ],
              const SizedBox(height: 30),
            ],
          );
        },
        loading: () => const LoadingBlock(message: 'Loading analysis...'),
        error: (e, _) => Center(child: Text('Could not load analysis. $e')),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Theme.of(context).cardTheme.color, borderRadius: BorderRadius.circular(16), border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight)), child: child);
  }
}

class _TextSection extends StatelessWidget {
  const _TextSection({required this.title, required this.body});
  final String title; final String body;
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)), const SizedBox(height: 8), Text(body, style: TextStyle(height: 1.6, color: isDark ? AppColors.textLightMuted : AppColors.textMuted))]);
  }
}

class _ListSection extends StatelessWidget {
  const _ListSection({required this.title, required this.items, this.icon = Icons.check_circle_outline, this.iconColor = AppColors.success});
  final String title; final List<String> items; final IconData icon; final Color iconColor;
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
      const SizedBox(height: 10),
      ...items.map((t) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Padding(padding: const EdgeInsets.only(top: 2), child: Icon(icon, size: 16, color: iconColor)), const SizedBox(width: 10), Expanded(child: Text(t, style: TextStyle(height: 1.5, color: isDark ? AppColors.textLightMuted : AppColors.textMuted)))]))),
    ]);
  }
}
