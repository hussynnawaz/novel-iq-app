import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printing/printing.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import '../../../app/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../models/analysis_models.dart';

class ReportDetailScreen extends ConsumerWidget {
  const ReportDetailScreen({super.key, required this.reportId});
  final String reportId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reports = ref.watch(reportsProvider).valueOrNull ?? [];
    final report = reports.where((r) => r.reportId == reportId).cast<ReportRecord?>().firstWhere((r) => true, orElse: () => null);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (report == null) return Scaffold(appBar: AppBar(), body: const LoadingBlock(message: 'Loading report...'));

    return Scaffold(
      appBar: AppBar(title: const Text('Report'), actions: [
        IconButton(icon: const Icon(Icons.share_outlined), tooltip: 'Share / Download PDF', onPressed: () => _exportPdf(context, report)),
      ]),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        const InfoBanner(message: 'Preliminary invention assessment report. For decision support only — not legal advice and not a patentability determination.', icon: Icons.gavel_outlined, color: AppColors.warning),
        const SizedBox(height: 16),
        Text(report.title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800, height: 1.25)),
        const SizedBox(height: 8),
        Text('Project: ${report.projectTitle}', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text('Generated: ${_fmt(report.generatedAt)}', style: TextStyle(color: isDark ? AppColors.textLightMuted : AppColors.textMuted)),
        const SizedBox(height: 18),
        if (report.preliminaryNoveltyScore != null) Center(child: NoveltyScoreGauge(score: report.preliminaryNoveltyScore!, size: 150)),
        const SizedBox(height: 18),
        _section(context, 'Executive summary', report.summary.isNotEmpty ? report.summary : 'No summary available.'),
        _section(context, 'Assessment status', 'Status: ${report.status}. This report was generated from the analysis record stored in Novel IQ. Where demo mode is used, findings are illustrative and require a connected AI backend for evidence-based results.'),
        _section(context, 'Recommended next steps', '• Connect the Novel IQ AI backend for real document parsing and prior-art retrieval.\n• Validate technical claims with a domain expert.\n• Conduct a professional prior-art search.\n• Consult a registered patent attorney before filing.'),
        const SizedBox(height: 10),
        PrimaryButton(label: 'Download / Share PDF', icon: Icons.download_rounded, onPressed: () => _exportPdf(context, report)),
        const SizedBox(height: 24),
      ]),
    );
  }

  Widget _section(BuildContext context, String title, String body) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(margin: const EdgeInsets.only(bottom: 14), padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Theme.of(context).cardTheme.color, borderRadius: BorderRadius.circular(14), border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.w700)), const SizedBox(height: 8), Text(body, style: TextStyle(height: 1.6, color: isDark ? AppColors.textLightMuted : AppColors.textMuted))]));
  }

  static String _fmt(DateTime? d) => d == null ? '—' : '${d.day}/${d.month}/${d.year} ${d.hour.toString().padLeft(2,'0')}:${d.minute.toString().padLeft(2,'0')}';

  Future<void> _exportPdf(BuildContext context, ReportRecord report) async {
    final doc = pw.Document();
    doc.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      build: (c) => [
        pw.Text('NOVEL IQ — Preliminary Invention Assessment Report', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 6),
        pw.Text('BIOSANCT (SMC-PRIVATE) LIMITED', style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
        pw.Divider(),
        pw.SizedBox(height: 8),
        pw.Text(report.title, style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 6),
        pw.Text('Project: ${report.projectTitle}'),
        pw.Text('Generated: ${_fmt(report.generatedAt)}'),
        pw.Text('Status: ${report.status}'),
        if (report.preliminaryNoveltyScore != null) pw.Text('Preliminary novelty indicator: ${report.preliminaryNoveltyScore!.toStringAsFixed(0)}/100'),
        pw.SizedBox(height: 12),
        pw.Text('Executive Summary', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 4),
        pw.Text(report.summary.isNotEmpty ? report.summary : 'No summary available.'),
        pw.SizedBox(height: 12),
        pw.Text('Important Notice', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 4),
        pw.Text('This report is a preliminary, AI-assisted decision-support output. It is not legal advice, not a patentability opinion, and not a substitute for professional prior-art search or review by a registered patent attorney.'),
        pw.SizedBox(height: 12),
        pw.Text('Recommended Next Steps', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
        pw.Bullet(text: 'Connect the Novel IQ AI backend for real document parsing and prior-art retrieval.'),
        pw.Bullet(text: 'Validate technical claims with a domain expert.'),
        pw.Bullet(text: 'Conduct a professional prior-art search.'),
        pw.Bullet(text: 'Consult a registered patent attorney before filing.'),
      ],
    ));
    await Printing.sharePdf(bytes: await doc.save(), filename: 'novel-iq-report.pdf');
  }
}

