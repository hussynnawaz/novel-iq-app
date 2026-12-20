import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../models/analysis_models.dart';
import '../../../models/research_project.dart';
import '../../onboarding/presentation/splash_screen.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProfileProvider).valueOrNull;
    final projects = ref.watch(projectsProvider).valueOrNull ?? const <ResearchProject>[];
    final analyses = ref.watch(analysesProvider).valueOrNull ?? const <AnalysisRecord>[];
    final notifications = ref.watch(notificationsProvider).valueOrNull ?? const <AppNotification>[];
    final unread = notifications.where((n) => !n.read).length;
    final name = (user?.fullName ?? ref.watch(authStateProvider).valueOrNull?.displayName ?? 'Researcher').split(' ').first;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final completed = analyses.where((a) => a.status == 'completed').length;
    final processing = analyses.where((a) => ['queued','extracting','analysing','comparing'].contains(a.status)).length;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    const NovelIqLogo(size: 40, showWordmark: false),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('NOVEL IQ', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 1.8, color: isDark ? Colors.white : AppColors.textDark)),
                      Text('Research Intelligence Workspace', style: TextStyle(fontSize: 11, color: isDark ? AppColors.textLightMuted : AppColors.textMuted)),
                    ])),
                    Stack(children: [
                      IconButton(onPressed: () => context.push('/app/notifications'), icon: const Icon(Icons.notifications_none_rounded), tooltip: 'Notifications'),
                      if (unread > 0) Positioned(right: 8, top: 8, child: Container(width: 10, height: 10, decoration: const BoxDecoration(color: AppColors.danger, shape: BoxShape.circle))),
                    ]),
                    const SizedBox(width: 4),
                    InkWell(
                      onTap: () => context.go('/app/profile'),
                      borderRadius: BorderRadius.circular(999),
                      child: CircleAvatar(radius: 20, backgroundColor: AppColors.primary.withValues(alpha: 0.15), backgroundImage: (user?.photoURL != null && user!.photoURL!.isNotEmpty) ? NetworkImage(user.photoURL!) : null,
                        child: (user?.photoURL == null || user!.photoURL!.isEmpty) ? Text(name.isNotEmpty ? name[0].toUpperCase() : 'N', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)) : null),
                    ),
                  ]),
                  const SizedBox(height: 24),
                  Text('Good ${_greeting()}, $name', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Text('Track your research, discover prior art, and generate preliminary novelty assessments.', style: TextStyle(color: isDark ? AppColors.textLightMuted : AppColors.textMuted, height: 1.5)),
                  const SizedBox(height: 20),
                  Row(children: [
                    Expanded(child: _ActionCard(title: 'New Project', subtitle: 'Start a research workspace', icon: Icons.create_new_folder_outlined, color: AppColors.primary, onTap: () => context.push('/app/projects/new'))),
                    const SizedBox(width: 12),
                    Expanded(child: _ActionCard(title: 'Analyse Research', subtitle: 'Submit for assessment', icon: Icons.analytics_outlined, color: AppColors.secondary, onTap: () => context.push('/app/analyses/new'))),
                  ]),
                  const SizedBox(height: 20),
                  GridView.count(
                    crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1.55,
                    children: [
                      _StatCard(label: 'Research Projects', value: '${projects.length}', icon: Icons.folder_outlined, color: AppColors.primary),
                      _StatCard(label: 'Analyses Submitted', value: '${analyses.length}', icon: Icons.biotech_outlined, color: AppColors.secondary),
                      _StatCard(label: 'Completed Reports', value: '$completed', icon: Icons.task_alt_rounded, color: AppColors.success),
                      _StatCard(label: 'Processing', value: '$processing', icon: Icons.hourglass_top_rounded, color: AppColors.warning),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const SectionHeader(title: 'Recent analyses'),
                  const SizedBox(height: 8),
                ]),
              ),
            ),
            if (analyses.isEmpty)
              SliverToBoxAdapter(child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _EmptyCard(icon: Icons.analytics_outlined, title: 'No analyses yet', message: 'Submit a research document to receive a preliminary novelty assessment and structured report.', action: 'Start analysis', onTap: () => context.push('/app/analyses/new')),
              ))
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList.separated(
                  itemCount: analyses.take(3).length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) => _AnalysisTile(item: analyses[i], onTap: () => context.push('/app/analyses/${analyses[i].analysisId}')),
                ),
              ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SectionHeader(title: 'Recent projects', action: projects.isNotEmpty ? 'View all' : null, onAction: () => context.go('/app/projects')),
                  const SizedBox(height: 8),
                ]),
              ),
            ),
            if (projects.isEmpty)
              SliverToBoxAdapter(child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _EmptyCard(icon: Icons.folder_open_outlined, title: 'Create your first project', message: 'Organise your research, documents, and analysis history in one secure workspace.', action: 'Create project', onTap: () => context.push('/app/projects/new')),
              ))
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList.separated(
                  itemCount: projects.take(3).length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final p = projects[i];
                    return _ProjectTile(project: p, onTap: () => context.push('/app/projects/${p.projectId}'));
                  },
                ),
              ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const SectionHeader(title: 'Getting started'),
                  const SizedBox(height: 8),
                  _TipRow(icon: Icons.upload_file_outlined, color: AppColors.primary, title: 'Upload a research document', subtitle: 'PDF and DOCX supported. Files are uploaded to Cloudinary; metadata stays in Firestore.'),
                  const SizedBox(height: 10),
                  _TipRow(icon: Icons.travel_explore_rounded, color: AppColors.secondary, title: 'Explore prior art', subtitle: 'Review demo patent matches and prepare for live AI-powered comparison.'),
                  const SizedBox(height: 10),
                  _TipRow(icon: Icons.shield_outlined, color: AppColors.success, title: 'Confidential by design', subtitle: 'Access is protected by Firebase Authentication and security rules.'),
                  const SizedBox(height: 24),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'morning';
    if (h < 17) return 'afternoon';
    return 'evening';
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({required this.title, required this.subtitle, required this.icon, required this.color, required this.onTap});
  final String title; final String subtitle; final IconData icon; final Color color; final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Ink(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(colors: [color.withValues(alpha: isDark ? 0.22 : 0.10), color.withValues(alpha: isDark ? 0.08 : 0.03)], begin: Alignment.topLeft, end: Alignment.bottomRight),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(width: 42, height: 42, decoration: BoxDecoration(color: color.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: color)),
          const SizedBox(height: 14),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
          const SizedBox(height: 4),
          Text(subtitle, style: TextStyle(fontSize: 11, color: isDark ? AppColors.textLightMuted : AppColors.textMuted, height: 1.4)),
        ]),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value, required this.icon, required this.color});
  final String label; final String value; final IconData icon; final Color color;
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Theme.of(context).cardTheme.color, borderRadius: BorderRadius.circular(16), border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Icon(icon, color: color, size: 18), const Spacer(), Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: isDark ? Colors.white : AppColors.textDark))]),
        const Spacer(),
        Text(label, style: TextStyle(fontSize: 12, color: isDark ? AppColors.textLightMuted : AppColors.textMuted)),
      ]),
    );
  }
}

class _AnalysisTile extends StatelessWidget {
  const _AnalysisTile({required this.item, required this.onTap});
  final AnalysisRecord item; final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(onTap: onTap, borderRadius: BorderRadius.circular(14), child: Ink(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Theme.of(context).cardTheme.color, borderRadius: BorderRadius.circular(14), border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight)),
      child: Row(children: [
        Container(width: 44, height: 44, decoration: BoxDecoration(color: AppColors.secondary.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.analytics_outlined, color: AppColors.secondary)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(item.projectTitle.isNotEmpty ? item.projectTitle : 'Research analysis', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(item.isDemo ? 'Demo mode • ${item.status}' : item.status, style: TextStyle(fontSize: 12, color: isDark ? AppColors.textLightMuted : AppColors.textMuted)),
        ])),
        StatusBadge(label: item.status),
      ]),
    ));
  }
}

class _ProjectTile extends StatelessWidget {
  const _ProjectTile({required this.project, required this.onTap});
  final ResearchProject project; final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(onTap: onTap, borderRadius: BorderRadius.circular(14), child: Ink(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Theme.of(context).cardTheme.color, borderRadius: BorderRadius.circular(14), border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight)),
      child: Row(children: [
        Container(width: 44, height: 44, decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.folder_outlined, color: AppColors.primary)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(project.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(project.researchArea.isNotEmpty ? project.researchArea : 'No research area set', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: isDark ? AppColors.textLightMuted : AppColors.textMuted)),
        ])),
        StatusBadge(label: project.status),
      ]),
    ));
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.icon, required this.title, required this.message, required this.action, required this.onTap});
  final IconData icon; final String title; final String message; final String action; final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: Theme.of(context).cardTheme.color, borderRadius: BorderRadius.circular(16), border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: AppColors.primary, size: 28),
        const SizedBox(height: 10),
        Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
        const SizedBox(height: 6),
        Text(message, style: TextStyle(color: isDark ? AppColors.textLightMuted : AppColors.textMuted, height: 1.5)),
        const SizedBox(height: 12),
        TextButton(onPressed: onTap, child: Text(action)),
      ]),
    );
  }
}

class _TipRow extends StatelessWidget {
  const _TipRow({required this.icon, required this.color, required this.title, required this.subtitle});
  final IconData icon; final Color color; final String title; final String subtitle;
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(width: 36, height: 36, decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: color, size: 20)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        const SizedBox(height: 2),
        Text(subtitle, style: TextStyle(fontSize: 12, color: isDark ? AppColors.textLightMuted : AppColors.textMuted, height: 1.45)),
      ])),
    ]);
  }
}

