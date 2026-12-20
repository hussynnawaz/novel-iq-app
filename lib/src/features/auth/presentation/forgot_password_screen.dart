import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../services/firebase/auth_service.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _loading = false;
  String? _error;
  bool _sent = false;
  @override
  void dispose() { _email.dispose(); super.dispose(); }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; });
    try {
      await ref.read(authServiceProvider).sendPasswordReset(_email.text);
      if (mounted) setState(() => _sent = true);
    } on FirebaseAuthException catch (e) {
      setState(() => _error = AuthService.friendlyError(e));
    } catch (_) {
      setState(() => _error = 'Could not send reset email. Please try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(title: const Text('Reset password')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SizedBox(height: 8),
              Container(width: 56, height: 56, decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(16)), child: const Icon(Icons.lock_reset_rounded, color: AppColors.primary)),
              const SizedBox(height: 20),
              Text('Forgot your password?', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text('Enter your email address and we\'ll send a secure reset link.', style: TextStyle(color: isDark ? AppColors.textLightMuted : AppColors.textMuted, height: 1.5)),
              const SizedBox(height: 24),
              if (_sent) ...[
                const InfoBanner(message: 'Password reset email sent. Check your inbox and spam folder, then follow the link to set a new password.', icon: Icons.check_circle_outline, color: AppColors.success),
                const SizedBox(height: 20),
                SecondaryButton(label: 'Send again', onPressed: () => setState(() => _sent = false)),
              ] else ...[
                if (_error != null) ...[InfoBanner(message: _error!, icon: Icons.error_outline, color: AppColors.danger), const SizedBox(height: 16)],
                AppTextField(
                  controller: _email, label: 'Email address', keyboardType: TextInputType.emailAddress, prefixIcon: Icons.mail_outline_rounded,
                  validator: (v) {
                    final value = (v ?? '').trim();
                    if (value.isEmpty) return 'Email is required';
                    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(value)) return 'Enter a valid email address';
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                PrimaryButton(label: 'Send reset link', loading: _loading, onPressed: _submit),
              ],
            ]),
          ),
        ),
      ),
    );
  }
}
