import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/providers.dart';
import '../../../core/theme/app_colors.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeControllerProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        const Text('Appearance', style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Theme.of(context).cardTheme.color, borderRadius: BorderRadius.circular(14), border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Theme', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(value: ThemeMode.system, label: Text('System'), icon: Icon(Icons.brightness_auto_outlined)),
                ButtonSegment(value: ThemeMode.light, label: Text('Light'), icon: Icon(Icons.light_mode_outlined)),
                ButtonSegment(value: ThemeMode.dark, label: Text('Dark'), icon: Icon(Icons.dark_mode_outlined)),
              ],
              selected: {mode},
              onSelectionChanged: (s) => ref.read(themeControllerProvider.notifier).setMode(s.first),
            ),
          ])),
        const SizedBox(height: 20),
        const Text('Account & security', style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        _action(context, Icons.lock_reset_outlined, 'Change password', 'Send a password reset email to your account address.', () async {
          final email = ref.read(authServiceProvider).currentUser?.email;
          if (email == null) return;
          await ref.read(authServiceProvider).sendPasswordReset(email);
          if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password reset email sent.')));
        }),
        _action(context, Icons.verified_outlined, 'Email verification', 'Resend verification email if needed.', () async {
          await ref.read(authServiceProvider).sendEmailVerification();
          if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Verification email sent (if not already verified).')));
        }),
        const SizedBox(height: 20),
        const Text('About Novel IQ', style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Theme.of(context).cardTheme.color, borderRadius: BorderRadius.circular(14), border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
            Text('Novel IQ', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            SizedBox(height: 4),
            Text('From Research to Innovation', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
            SizedBox(height: 10),
            Text('Novel IQ is an AI-powered research-to-patent discovery platform developed under BIOSANCT (SMC-PRIVATE) LIMITED. It helps researchers organise work, discover prior art, and receive preliminary novelty indicators.', style: TextStyle(height: 1.5)),
            SizedBox(height: 10),
            Text('Important: AI-generated outputs are preliminary decision-support information and do not constitute legal advice or a guarantee of patentability.', style: TextStyle(height: 1.5)),
          ])),
        const SizedBox(height: 12),
        _action(context, Icons.privacy_tip_outlined, 'Privacy & terms', 'Review how Novel IQ handles data.', () => _showLegal(context)),
        const SizedBox(height: 24),
        TextButton.icon(onPressed: () async { await ref.read(authServiceProvider).signOut(); if (context.mounted) context.go('/login'); }, icon: const Icon(Icons.logout_rounded, color: AppColors.danger), label: const Text('Sign out', style: TextStyle(color: AppColors.danger))),
        const SizedBox(height: 12),
        const Center(child: Text('© BIOSANCT (SMC-PRIVATE) LIMITED', style: TextStyle(fontSize: 11, color: AppColors.textMuted))),
        const SizedBox(height: 20),
      ]),
    );
  }

  Widget _action(BuildContext context, IconData icon, String title, String subtitle, VoidCallback onTap) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(margin: const EdgeInsets.only(bottom: 10), child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(14), child: Ink(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Theme.of(context).cardTheme.color, borderRadius: BorderRadius.circular(14), border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight)),
      child: Row(children: [Icon(icon, color: AppColors.primary), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.w600)), const SizedBox(height: 2), Text(subtitle, style: TextStyle(fontSize: 12, color: isDark ? AppColors.textLightMuted : AppColors.textMuted))])), const Icon(Icons.chevron_right_rounded)]))));
  }

  void _showLegal(BuildContext context) {
    showDialog(context: context, builder: (c) => AlertDialog(title: const Text('Privacy & Terms'), content: const SingleChildScrollView(child: Text('Novel IQ stores account and research metadata in Firebase (Auth, Firestore, Storage). Uploaded documents are protected by Firebase Security Rules and should only be accessible to their owners. Do not upload content you are not authorised to share.\n\nAI outputs are preliminary decision-support information, not legal advice or patentability guarantees. BIOSANCT (SMC-PRIVATE) LIMITED provides Novel IQ for research support purposes. For patent filing decisions, consult a qualified patent professional.\n\nFor data access/deletion requests, contact BIOSANCT.', style: TextStyle(height: 1.5))), actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('Close'))]));
  }
}
