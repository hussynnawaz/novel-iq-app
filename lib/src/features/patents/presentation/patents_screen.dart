import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../services/ai/ai_service.dart';

class PatentsScreen extends ConsumerStatefulWidget {
  const PatentsScreen({super.key});
  @override
  ConsumerState<PatentsScreen> createState() => _PatentsScreenState();
}

class _PatentsScreenState extends ConsumerState<PatentsScreen> {
  String _q = '';
  String _jurisdiction = 'All';
  bool _savedOnly = false;

  @override
  Widget build(BuildContext context) {
    final uid = ref.watch(authStateProvider).valueOrNull?.uid;
    final items = DemoPatentCatalog.items;
    final jurisdictions = ['All', ...{...items.map((e) => e.jurisdiction)}];
    final filtered = items.where((p) {
      final q = _q.toLowerCase();
      final matchQ = q.isEmpty || p.title.toLowerCase().contains(q) || p.publicationNumber.toLowerCase().contains(q) || p.abstract.toLowerCase().contains(q);
      final matchJ = _jurisdiction == 'All' || p.jurisdiction == _jurisdiction;
      return matchQ && matchJ;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Patent discovery')),
      body: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 0), child: Column(children: [
          const InfoBanner(message: 'Demo patent records shown. Connect the Novel IQ AI backend for live patent/publication retrieval and semantic matching.', icon: Icons.info_outline, color: AppColors.info),
          const SizedBox(height: 12),
          TextField(onChanged: (v) => setState(() => _q = v.trim()), decoration: const InputDecoration(hintText: 'Search patents, numbers, keywords...', prefixIcon: Icon(Icons.search_rounded))),
        ])),
        SizedBox(height: 52, child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10), children: [
          ChoiceChip(label: const Text('Saved only'), selected: _savedOnly, onSelected: (v) => setState(() => _savedOnly = v)),
          const SizedBox(width: 8),
          ...jurisdictions.map((j) => Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(label: Text(j), selected: _jurisdiction == j, onSelected: (_) => setState(() => _jurisdiction = j)))),
        ])),
        Expanded(
          child: uid == null ? const SizedBox() : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance.collection('users').doc(uid).collection('bookmarks').snapshots(),
            builder: (context, snap) {
              final savedIds = <String>{};
              if (snap.hasData) {
                for (final d in snap.data!.docs) { savedIds.add(d.id); }
              }
              var list = filtered.where((p) => !_savedOnly || savedIds.contains(p.patentId)).toList();
              if (list.isEmpty) return const EmptyState(icon: Icons.search_off_rounded, title: 'No patents found', message: 'Try a different search term or filter.');
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final p = list[i];
                  final saved = savedIds.contains(p.patentId);
                  final isDark = Theme.of(context).brightness == Brightness.dark;
                  return InkWell(
                    onTap: () => context.push('/app/patents/${p.patentId}'),
                    borderRadius: BorderRadius.circular(14),
                    child: Ink(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: Theme.of(context).cardTheme.color, borderRadius: BorderRadius.circular(14), border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Expanded(child: Text(p.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, height: 1.35))),
                          IconButton(
                            onPressed: () async {
                              final refDoc = FirebaseFirestore.instance.collection('users').doc(uid).collection('bookmarks').doc(p.patentId);
                              if (saved) { await refDoc.delete(); } else { await refDoc.set({'patentId': p.patentId, 'savedAt': FieldValue.serverTimestamp()}); }
                            },
                            icon: Icon(saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded, color: AppColors.primary),
                            tooltip: saved ? 'Remove bookmark' : 'Save patent',
                          ),
                        ]),
                        Text(p.publicationNumber, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 12)),
                        const SizedBox(height: 8),
                        Text(p.abstract, maxLines: 3, overflow: TextOverflow.ellipsis, style: TextStyle(color: isDark ? AppColors.textLightMuted : AppColors.textMuted, height: 1.45, fontSize: 12)),
                        const SizedBox(height: 10),
                        Wrap(spacing: 8, runSpacing: 8, children: [
                          StatusBadge(label: p.jurisdiction, color: AppColors.secondary),
                          if (p.relevanceScore != null) StatusBadge(label: 'Relevance ${(p.relevanceScore! * 100).toStringAsFixed(0)}%', color: AppColors.success),
                          StatusBadge(label: 'Demo', color: AppColors.info),
                        ]),
                      ]),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ]),
    );
  }
}
