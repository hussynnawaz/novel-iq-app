import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/common_widgets.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationsProvider);
    final uid = ref.watch(authStateProvider).valueOrNull?.uid;
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications'), actions: [
        if (uid != null) TextButton(onPressed: () => ref.read(dbServiceProvider).markAllNotificationsRead(uid), child: const Text('Mark all read')),
      ]),
      body: notifications.when(
        data: (items) {
          if (items.isEmpty) return const EmptyState(icon: Icons.notifications_none_rounded, title: 'No notifications', message: 'You\'ll see uploads, analysis updates, and report activity here.');
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final n = items[i];
              final isDark = Theme.of(context).brightness == Brightness.dark;
              return InkWell(
                onTap: () => ref.read(dbServiceProvider).markNotificationRead(n.notificationId),
                borderRadius: BorderRadius.circular(14),
                child: Ink(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: n.read ? Theme.of(context).cardTheme.color : AppColors.primary.withValues(alpha: isDark ? 0.10 : 0.05), borderRadius: BorderRadius.circular(14), border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight)),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Container(width: 40, height: 40, decoration: BoxDecoration(color: _color(n.type).withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)), child: Icon(_icon(n.type), color: _color(n.type), size: 20)),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [Expanded(child: Text(n.title, style: TextStyle(fontWeight: n.read ? FontWeight.w600 : FontWeight.w800))), if (!n.read) Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle))]),
                      const SizedBox(height: 4),
                      Text(n.message, style: TextStyle(height: 1.45, color: isDark ? AppColors.textLightMuted : AppColors.textMuted, fontSize: 13)),
                      const SizedBox(height: 6),
                      Text(_fmt(n.createdAt), style: TextStyle(fontSize: 11, color: isDark ? AppColors.textLightMuted : AppColors.textMuted)),
                    ])),
                  ]),
                ),
              );
            },
          );
        },
        loading: () => const LoadingBlock(message: 'Loading notifications...'),
        error: (e, _) => Center(child: Text('Could not load notifications. $e')),
      ),
    );
  }

  static IconData _icon(String t) {
    switch (t) { case 'upload_completed': return Icons.upload_file_outlined; case 'analysis_started': return Icons.hourglass_top_rounded; case 'analysis_completed': return Icons.check_circle_outline; case 'analysis_failed': return Icons.error_outline; default: return Icons.notifications_none_rounded; }
  }
  static Color _color(String t) {
    switch (t) { case 'upload_completed': return AppColors.primary; case 'analysis_started': return AppColors.warning; case 'analysis_completed': return AppColors.success; case 'analysis_failed': return AppColors.danger; default: return AppColors.secondary; }
  }
  static String _fmt(DateTime? d) => d == null ? '' : '${d.day}/${d.month}/${d.year} ${d.hour.toString().padLeft(2,'0')}:${d.minute.toString().padLeft(2,'0')}';
}
