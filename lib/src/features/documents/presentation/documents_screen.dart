import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../models/research_document.dart';
import '../../../models/research_project.dart';
import '../../../models/analysis_models.dart';

class DocumentsScreen extends ConsumerStatefulWidget {
  const DocumentsScreen({super.key, this.projectId});
  final String? projectId;
  @override
  ConsumerState<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends ConsumerState<DocumentsScreen> {
  bool _uploading = false;
  double _progress = 0;
  String? _statusText;

  Future<void> _pickAndUpload() async {
    final uid = ref.read(authStateProvider).valueOrNull?.uid;
    if (uid == null) return;
    final projects = ref.read(projectsProvider).valueOrNull ?? [];
    if (projects.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Create a project first, then upload documents.')));
      return;
    }
    String selectedProjectId = widget.projectId ?? projects.first.projectId;

    final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf', 'docx'], withData: false);
    if (result == null || result.files.single.path == null) return;
    final file = File(result.files.single.path!);
    final name = result.files.single.name;
    final ext = name.split('.').last.toLowerCase();
    if (!['pdf', 'docx'].contains(ext)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Only PDF and DOCX files are supported.')));
      return;
    }
    final size = await file.length();
    if (size > 15 * 1024 * 1024) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('File is too large. Maximum size is 15 MB.')));
      return;
    }

    final titleController = TextEditingController(text: name.replaceAll(RegExp(r'\.[^.]+$'), ''));
    final descController = TextEditingController();
    String category = 'Research Paper';

    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (c) => Padding(
        padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: MediaQuery.of(c).viewInsets.bottom + 20),
        child: StatefulBuilder(builder: (c, setM) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Upload document', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 14),
          if (widget.projectId == null) DropdownButtonFormField<String>(
            value: selectedProjectId,
            decoration: const InputDecoration(labelText: 'Project'),
            items: projects.map((p) => DropdownMenuItem(value: p.projectId, child: Text(p.title, overflow: TextOverflow.ellipsis))).toList(),
            onChanged: (v) => setM(() => selectedProjectId = v ?? selectedProjectId),
          ),
          if (widget.projectId == null) const SizedBox(height: 12),
          TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Document title')),
          const SizedBox(height: 12),
          TextField(controller: descController, decoration: const InputDecoration(labelText: 'Description (optional)')),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(value: category, decoration: const InputDecoration(labelText: 'Category'), items: const [
            DropdownMenuItem(value: 'Research Paper', child: Text('Research Paper')),
            DropdownMenuItem(value: 'Dissertation', child: Text('Dissertation')),
            DropdownMenuItem(value: 'Technical Report', child: Text('Technical Report')),
            DropdownMenuItem(value: 'Patent Draft', child: Text('Patent Draft')),
            DropdownMenuItem(value: 'Other', child: Text('Other')),
          ], onChanged: (v) => setM(() => category = v ?? category)),
          const SizedBox(height: 16),
          SizedBox(width: double.infinity, height: 48, child: ElevatedButton(onPressed: () => Navigator.pop(c, true), child: const Text('Upload document'))),
        ])),
      ),
    );
    if (confirmed != true) return;

    setState(() { _uploading = true; _progress = 0; _statusText = 'Uploading $name...'; });
    try {
      final db = ref.read(dbServiceProvider);
      // create metadata record first (status uploading)
      final docId = await db.createDocumentRecord(ResearchDocument(
        documentId: '', ownerId: uid, projectId: selectedProjectId, title: titleController.text.trim().isEmpty ? name : titleController.text.trim(),
        originalFileName: name, storagePath: '', mimeType: ext == 'pdf' ? 'application/pdf' : 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
        fileSize: size, status: 'uploading', description: descController.text.trim(), category: category,
      ));
      final uploaded = await db.uploadDocumentFile(
        ownerId: uid, projectId: selectedProjectId, file: file, fileName: name,
        onProgress: (p) { if (mounted) setState(() => _progress = p); },
      );
      await db.updateDocument(docId, {
        'storagePath': uploaded.storagePath,
        'downloadURL': uploaded.downloadURL,
        'status': 'uploaded',
      });
      await db.createNotification(AppNotification(notificationId: '', userId: uid, title: 'Document uploaded', message: '"${titleController.text.trim().isEmpty ? name : titleController.text.trim()}" was uploaded securely.', type: 'upload_completed', read: false, route: '/app/documents?projectId=$selectedProjectId'));
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Document uploaded successfully.')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Upload failed. Please check your connection and try again.')));
    } finally {
      if (mounted) setState(() { _uploading = false; _statusText = null; _progress = 0; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final docs = ref.watch(documentsProvider(widget.projectId)).valueOrNull ?? [];
    final projects = ref.watch(projectsProvider).valueOrNull ?? [];
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: Text(widget.projectId == null ? 'Documents' : 'Project documents')),
      floatingActionButton: FloatingActionButton.extended(onPressed: _uploading ? null : _pickAndUpload, icon: const Icon(Icons.upload_file_outlined), label: const Text('Upload')),
      body: Column(children: [
        if (_uploading)
          Container(
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.primary.withValues(alpha: 0.2))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_statusText ?? 'Uploading...', style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 10),
              LinearProgressIndicator(value: _progress == 0 ? null : _progress, color: AppColors.primary, backgroundColor: AppColors.primary.withValues(alpha: 0.12)),
              const SizedBox(height: 6),
              Text('${(_progress * 100).toStringAsFixed(0)}%', style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
            ]),
          ),
        Expanded(
          child: docs.isEmpty
              ? EmptyState(icon: Icons.description_outlined, title: 'No documents yet', message: 'Upload a PDF or DOCX research document. Files are uploaded to Cloudinary and metadata is stored in Firestore.', actionLabel: 'Upload document', onAction: _pickAndUpload)
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                  itemCount: docs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final d = docs[i];
                    final projectName = projects.where((p) => p.projectId == d.projectId).cast<ResearchProject?>().firstWhere((p) => true, orElse: () => null)?.title ?? 'Project';
                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: Theme.of(context).cardTheme.color, borderRadius: BorderRadius.circular(14), border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Container(width: 42, height: 42, decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)), child: Icon(d.originalFileName.toLowerCase().endsWith('.pdf') ? Icons.picture_as_pdf_outlined : Icons.article_outlined, color: AppColors.primary)),
                          const SizedBox(width: 12),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(d.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                            const SizedBox(height: 2),
                            Text(d.originalFileName, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: isDark ? AppColors.textLightMuted : AppColors.textMuted)),
                          ])),
                          PopupMenuButton<String>(
                            onSelected: (v) async {
                              if (v == 'delete') {
                                final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(title: const Text('Delete document?'), content: const Text('This removes the document metadata and stored file. This cannot be undone.'), actions: [TextButton(onPressed: () => Navigator.pop(c,false), child: const Text('Cancel')), FilledButton(style: FilledButton.styleFrom(backgroundColor: AppColors.danger), onPressed: ()=>Navigator.pop(c,true), child: const Text('Delete'))]));
                                if (ok == true) { await ref.read(dbServiceProvider).deleteDocument(d); }
                              }
                            },
                            itemBuilder: (_) => const [PopupMenuItem(value: 'delete', child: Text('Delete'))],
                          ),
                        ]),
                        const SizedBox(height: 10),
                        Wrap(spacing: 8, runSpacing: 8, children: [
                          StatusBadge(label: d.status),
                          _smallMeta(Icons.folder_outlined, projectName),
                          _smallMeta(Icons.sd_storage_outlined, _fmtSize(d.fileSize)),
                          if (d.category != null && d.category!.isNotEmpty) _smallMeta(Icons.label_outline, d.category!),
                        ]),
                      ]),
                    );
                  },
                ),
        ),
      ]),
    );
  }

  Widget _smallMeta(IconData icon, String text) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(mainAxisSize: MainAxisSize.min, children: [Icon(icon, size: 13, color: isDark ? AppColors.textLightMuted : AppColors.textMuted), const SizedBox(width: 4), Text(text, style: TextStyle(fontSize: 11, color: isDark ? AppColors.textLightMuted : AppColors.textMuted))]);
  }

  String _fmtSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}







