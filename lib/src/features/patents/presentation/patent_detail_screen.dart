import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../app/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../services/ai/ai_service.dart';

class PatentDetailScreen extends ConsumerWidget {
  const PatentDetailScreen({super.key, required this.patentId});
  final String patentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = DemoPatentCatalog.items.where((e) => e.patentId == patentId).cast().firstWhere((e) => true, orElse: () => null);
    final uid = ref.watch(authStateProvider).valueOrNull?.uid;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (p == null) return Scaffold(appBar: AppBar(), body: const Center(child: Text('Patent not found.')));
    return Scaffold(
      appBar: AppBar(title: const Text('Patent detail'), actions: [
        if (uid != null) StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance.collection('users').doc(uid).collection('bookmarks').doc(p.patentId).snapshots(),
          builder: (context, snap) {
            final saved = snap.data?.exists ?? false;
            return IconButton(
              onPressed: () async {
                final refDoc = FirebaseFirestore.instance.collection('users').doc(uid).collection('bookmarks').doc(p.patentId);
                if (saved) { await refDoc.delete(); } else { await refDoc.set({'patentId': p.patentId, 'savedAt': FieldValue.serverTimestamp()}); }
              },
              icon: Icon(saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded),
              tooltip: saved ? 'Remove bookmark' : 'Save patent',
            );
          },
        )
      ]),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        const InfoBanner(message: 'Demo record for UI demonstration. Not a live patent database result.', icon: Icons.info_outline, color: AppColors.info),
        const SizedBox(height: 16),
        Text(p.title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800, height: 1.25)),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: [
          StatusBadge(label: p.publicationNumber, color: AppColors.primary),
          StatusBadge(label: p.jurisdiction, color: AppColors.secondary),
          if (p.relevanceScore != null) StatusBadge(label: 'Relevance ${(p.relevanceScore! * 100).toStringAsFixed(0)}%', color: AppColors.success),
        ]),
        const SizedBox(height: 18),
        _block(context, 'Abstract', p.abstract),
        _kv(context, 'Inventor(s)', p.inventors.join(', ')),
        _kv(context, 'Assignee / Applicant', p.assignee),
        _kv(context, 'Publication date', p.publicationDate),
        _kv(context, 'Jurisdiction', p.jurisdiction),
        const SizedBox(height: 14),
        Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Theme.of(context).cardTheme.color, borderRadius: BorderRadius.circular(14), border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Matched research features (demo)', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            ...p.matchedFeatures.map((f) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(children: [const Icon(Icons.check_circle_outline, size: 16, color: AppColors.success), const SizedBox(width: 8), Expanded(child: Text(f))]))),
          ]),
        ),
        const SizedBox(height: 20),
        SecondaryButton(label: 'Open source link', icon: Icons.open_in_new_rounded, onPressed: () async {
          final uri = Uri.parse(p.sourceURL);
          if (await canLaunchUrl(uri)) { await launchUrl(uri, mode: LaunchMode.externalApplication); }
        }),
        const SizedBox(height: 10),
        const Text('Source links open external patent databases. Always verify details at the original source.', style: TextStyle(fontSize: 12, color: AppColors.textMuted, height: 1.4)),
      ]),
    );
  }

  Widget _block(BuildContext context, String title, String body) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(margin: const EdgeInsets.only(bottom: 14), padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Theme.of(context).cardTheme.color, borderRadius: BorderRadius.circular(14), border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.w700)), const SizedBox(height: 8), Text(body, style: TextStyle(height: 1.6, color: isDark ? AppColors.textLightMuted : AppColors.textMuted))]));
  }

  Widget _kv(BuildContext context, String k, String v) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(padding: const EdgeInsets.only(bottom: 10), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [SizedBox(width: 140, child: Text(k, style: TextStyle(color: isDark ? AppColors.textLightMuted : AppColors.textMuted, fontSize: 13))), Expanded(child: Text(v, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)))]));
  }
}
