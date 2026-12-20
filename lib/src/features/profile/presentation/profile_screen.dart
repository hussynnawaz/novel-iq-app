import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/common_widgets.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider).valueOrNull;
    final authUser = ref.watch(authStateProvider).valueOrNull;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final name = profile?.fullName ?? authUser?.displayName ?? 'Novel IQ User';
    final email = profile?.email ?? authUser?.email ?? '';

    return Scaffold(
      appBar: AppBar(title: const Text('Profile'), actions: [IconButton(onPressed: () => context.push('/app/settings'), icon: const Icon(Icons.settings_outlined))]),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Center(child: Column(children: [
          CircleAvatar(radius: 42, backgroundColor: AppColors.primary.withValues(alpha: 0.15), backgroundImage: (profile?.photoURL != null && profile!.photoURL!.isNotEmpty) ? NetworkImage(profile.photoURL!) : null, child: (profile?.photoURL == null || profile!.photoURL!.isEmpty) ? Text(name.isNotEmpty ? name[0].toUpperCase() : 'N', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.primary)) : null),
          const SizedBox(height: 14),
          Text(name, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(email, style: TextStyle(color: isDark ? AppColors.textLightMuted : AppColors.textMuted)),
          const SizedBox(height: 10),
          StatusBadge(label: profile?.userType ?? 'Researcher', color: AppColors.primary),
        ])),
        const SizedBox(height: 24),
        _tile(context, Icons.badge_outlined, 'Full name', name),
        _tile(context, Icons.mail_outline_rounded, 'Email', email),
        _tile(context, Icons.school_outlined, 'User category', profile?.userType ?? '—'),
        _tile(context, Icons.account_balance_outlined, 'Institution', (profile?.institutionName != null && profile!.institutionName!.isNotEmpty) ? profile.institutionName! : 'Not set'),
        _tile(context, Icons.verified_user_outlined, 'Email verified', (authUser?.emailVerified ?? false) ? 'Yes' : 'No'),
        const SizedBox(height: 16),
        PrimaryButton(label: 'Edit profile', icon: Icons.edit_outlined, onPressed: () => _showEdit(context, ref, profile?.fullName ?? name, profile?.userType ?? 'Researcher', profile?.institutionName ?? '')),
        const SizedBox(height: 12),
        SecondaryButton(label: 'Settings', icon: Icons.settings_outlined, onPressed: () => context.push('/app/settings')),
        const SizedBox(height: 12),
        TextButton.icon(onPressed: () async { await ref.read(authServiceProvider).signOut(); if (context.mounted) context.go('/login'); }, icon: const Icon(Icons.logout_rounded, color: AppColors.danger), label: const Text('Sign out', style: TextStyle(color: AppColors.danger))),
      ]),
    );
  }

  Widget _tile(BuildContext context, IconData icon, String label, String value) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Theme.of(context).cardTheme.color, borderRadius: BorderRadius.circular(14), border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight)),
      child: Row(children: [Icon(icon, color: AppColors.primary), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: TextStyle(fontSize: 12, color: isDark ? AppColors.textLightMuted : AppColors.textMuted)), const SizedBox(height: 2), Text(value, style: const TextStyle(fontWeight: FontWeight.w600))]))]));
  }

  void _showEdit(BuildContext context, WidgetRef ref, String name, String type, String institution) {
    final nameCtrl = TextEditingController(text: name);
    final instCtrl = TextEditingController(text: institution);
    String selected = type;
    showModalBottomSheet(context: context, isScrollControlled: true, builder: (c) => Padding(
      padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: MediaQuery.of(c).viewInsets.bottom + 20),
      child: StatefulBuilder(builder: (c, setM) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Edit profile', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 14),
        TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Full name')),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(value: selected, decoration: const InputDecoration(labelText: 'User category'), items: const ['Student','Researcher','Faculty','Institutional User','Other'].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(), onChanged: (v) => setM(() => selected = v ?? selected)),
        const SizedBox(height: 12),
        TextField(controller: instCtrl, decoration: const InputDecoration(labelText: 'Institution')),
        const SizedBox(height: 16),
        SizedBox(width: double.infinity, height: 48, child: ElevatedButton(onPressed: () async {
          await ref.read(authServiceProvider).updateProfile(fullName: nameCtrl.text, userType: selected, institutionName: instCtrl.text);
          if (context.mounted) Navigator.pop(c);
        }, child: const Text('Save changes'))),
      ])),
    ));
  }
}

