import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../services/firebase/auth_service.dart';
import '../../onboarding/presentation/splash_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});
  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() { _email.dispose(); _password.dispose(); super.dispose(); }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; });
    try {
      await ref.read(authServiceProvider).signIn(email: _email.text, password: _password.text);
      if (mounted) context.go('/splash');
    } on FirebaseAuthException catch (e) {
      setState(() => _error = AuthService.friendlyError(e));
    } catch (_) {
      setState(() => _error = 'Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SizedBox(height: 24),
              const NovelIqLogo(size: 52, showWordmark: true),
              const SizedBox(height: 36),
              Text('Welcome back', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text('Sign in to continue your research intelligence workspace.', style: TextStyle(color: isDark ? AppColors.textLightMuted : AppColors.textMuted, height: 1.5)),
              const SizedBox(height: 28),
              if (_error != null) ...[InfoBanner(message: _error!, icon: Icons.error_outline, color: AppColors.danger), const SizedBox(height: 16)],
              AppTextField(
                controller: _email,
                label: 'Email address',
                hint: 'you@university.edu',
                keyboardType: TextInputType.emailAddress,
                prefixIcon: Icons.mail_outline_rounded,
                textInputAction: TextInputAction.next,
                validator: (v) {
                  final value = (v ?? '').trim();
                  if (value.isEmpty) return 'Email is required';
                  if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(value)) return 'Enter a valid email address';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _password,
                label: 'Password',
                prefixIcon: Icons.lock_outline_rounded,
                obscureText: _obscure,
                textInputAction: TextInputAction.done,
                suffix: IconButton(
                  onPressed: () => setState(() => _obscure = !_obscure),
                  icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                  tooltip: _obscure ? 'Show password' : 'Hide password',
                ),
                validator: (v) => (v == null || v.isEmpty) ? 'Password is required' : null,
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(onPressed: () => context.push('/forgot-password'), child: const Text('Forgot password?')),
              ),
              const SizedBox(height: 12),
              PrimaryButton(label: 'Sign in', loading: _loading, onPressed: _login, icon: Icons.arrow_forward_rounded),
              const SizedBox(height: 20),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text('New to Novel IQ? ', style: TextStyle(color: isDark ? AppColors.textLightMuted : AppColors.textMuted)),
                TextButton(onPressed: () => context.push('/register'), child: const Text('Create account')),
              ]),
              const SizedBox(height: 24),
              Text('By signing in you agree to use Novel IQ responsibly. AI outputs are preliminary decision-support information, not legal advice.',
                textAlign: TextAlign.center, style: TextStyle(fontSize: 11, height: 1.5, color: isDark ? AppColors.textLightMuted.withValues(alpha: 0.7) : AppColors.textMuted)),
            ]),
          ),
        ),
      ),
    );
  }
}
