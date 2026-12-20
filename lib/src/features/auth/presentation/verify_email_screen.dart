import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/common_widgets.dart';

class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({super.key});
  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen> {
  bool _sending = false;
  bool _checking = false;
  String? _message;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // periodic check
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _check(silent: true));
  }

  @override
  void dispose() { _timer?.cancel(); super.dispose(); }

  Future<void> _resend() async {
    setState(() { _sending = true; _message = null; });
    try {
      await ref.read(authServiceProvider).sendEmailVerification();
      setState(() => _message = 'Verification email sent. Please check your inbox.');
    } catch (_) {
      setState(() => _message = 'Could not send verification email. Please try again shortly.');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _check({bool silent = false}) async {
    if (_checking) return;
    setState(() { _checking = true; if (!silent) _message = null; });
    try {
      await ref.read(authServiceProvider).syncEmailVerified();
      final user = ref.read(authServiceProvider).currentUser;
      await user?.reload();
      final refreshed = ref.read(authServiceProvider).currentUser;
      if (refreshed?.emailVerified == true && mounted) {
        context.go('/app/dashboard');
      } else if (!silent && mounted) {
        setState(() => _message = 'Email not verified yet. After clicking the link, tap "I\'ve verified".');
      }
    } catch (_) {
      if (!silent) setState(() => _message = 'Could not check verification status. Try again.');
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = ref.watch(authServiceProvider).currentUser?.email ?? '';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verify your email'),
        actions: [TextButton(onPressed: () async { await ref.read(authServiceProvider).signOut(); if (mounted) context.go('/login'); }, child: const Text('Sign out'))],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SizedBox(height: 12),
            Container(width: 64, height: 64, decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(18)), child: const Icon(Icons.mark_email_unread_outlined, color: AppColors.primary, size: 32)),
            const SizedBox(height: 24),
            Text('Check your inbox', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            Text('We sent a verification link to', style: TextStyle(color: isDark ? AppColors.textLightMuted : AppColors.textMuted)),
            const SizedBox(height: 4),
            Text(email, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            Text('Verify your email to secure your account and access your Novel IQ workspace. This helps protect confidential research data.', style: TextStyle(color: isDark ? AppColors.textLightMuted : AppColors.textMuted, height: 1.5)),
            const SizedBox(height: 20),
            if (_message != null) ...[InfoBanner(message: _message!, icon: Icons.info_outline, color: AppColors.info), const SizedBox(height: 16)],
            PrimaryButton(label: 'I\'ve verified my email', loading: _checking, onPressed: () => _check(), icon: Icons.verified_outlined),
            const SizedBox(height: 12),
            SecondaryButton(label: _sending ? 'Sending...' : 'Resend verification email', onPressed: _sending ? null : _resend, icon: Icons.send_outlined),
            const Spacer(),
            Text('Didn\'t receive it? Check spam/junk, or confirm you used the correct email address.', style: TextStyle(fontSize: 12, color: isDark ? AppColors.textLightMuted : AppColors.textMuted, height: 1.5)),
          ]),
        ),
      ),
    );
  }
}
