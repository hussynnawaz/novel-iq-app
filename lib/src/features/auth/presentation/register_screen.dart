import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../services/firebase/auth_service.dart';
import '../../onboarding/presentation/splash_screen.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});
  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _institution = TextEditingController();
  String _userType = 'Researcher';
  bool _obscure = true;
  bool _obscure2 = true;
  bool _accepted = false;
  bool _loading = false;
  String? _error;

  static const _types = ['Student', 'Researcher', 'Faculty', 'Institutional User', 'Other'];

  @override
  void dispose() { _name.dispose(); _email.dispose(); _password.dispose(); _confirm.dispose(); _institution.dispose(); super.dispose(); }

  Future<void> _register() async {
    final valid = _formKey.currentState!.validate();
    if (!valid) return;
    if (!_accepted) { setState(() => _error = 'Please accept the Terms and Privacy Policy to continue.'); return; }
    setState(() { _loading = true; _error = null; });
    try {
      await ref.read(authServiceProvider).register(
        fullName: _name.text,
        email: _email.text,
        password: _password.text,
        userType: _userType,
        institutionName: _institution.text,
      );
      if (mounted) context.go('/verify-email');
    } on FirebaseAuthException catch (e) {
      setState(() => _error = AuthService.friendlyError(e));
    } catch (_) {
      setState(() => _error = 'Could not create your account. Please try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(title: const Text('Create account')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const NovelIqLogo(size: 44, showWordmark: true),
              const SizedBox(height: 24),
              Text('Join Novel IQ', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text('Create your secure workspace for research-to-patent discovery.', style: TextStyle(color: isDark ? AppColors.textLightMuted : AppColors.textMuted, height: 1.5)),
              const SizedBox(height: 24),
              if (_error != null) ...[InfoBanner(message: _error!, icon: Icons.error_outline, color: AppColors.danger), const SizedBox(height: 16)],
              AppTextField(
                controller: _name, label: 'Full name', prefixIcon: Icons.person_outline_rounded, textInputAction: TextInputAction.next,
                validator: (v) => (v == null || v.trim().length < 2) ? 'Enter your full name' : null,
              ),
              const SizedBox(height: 14),
              AppTextField(
                controller: _email, label: 'Email address', hint: 'you@university.edu', keyboardType: TextInputType.emailAddress, prefixIcon: Icons.mail_outline_rounded, textInputAction: TextInputAction.next,
                validator: (v) {
                  final value = (v ?? '').trim();
                  if (value.isEmpty) return 'Email is required';
                  if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(value)) return 'Enter a valid email address';
                  return null;
                },
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: _userType,
                decoration: const InputDecoration(labelText: 'User category', prefixIcon: Icon(Icons.badge_outlined)),
                items: _types.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                onChanged: (v) => setState(() => _userType = v ?? 'Researcher'),
              ),
              const SizedBox(height: 14),
              AppTextField(
                controller: _institution, label: 'Institution name (optional)', prefixIcon: Icons.account_balance_outlined, textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 14),
              AppTextField(
                controller: _password, label: 'Password', prefixIcon: Icons.lock_outline_rounded, obscureText: _obscure, textInputAction: TextInputAction.next,
                suffix: IconButton(onPressed: () => setState(() => _obscure = !_obscure), icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined)),
                validator: (v) {
                  final value = v ?? '';
                  if (value.length < 8) return 'Password must be at least 8 characters';
                  if (!RegExp(r'[A-Za-z]').hasMatch(value) || !RegExp(r'[0-9]').hasMatch(value)) return 'Use letters and numbers for a stronger password';
                  return null;
                },
              ),
              const SizedBox(height: 14),
              AppTextField(
                controller: _confirm, label: 'Confirm password', prefixIcon: Icons.lock_outline_rounded, obscureText: _obscure2, textInputAction: TextInputAction.done,
                suffix: IconButton(onPressed: () => setState(() => _obscure2 = !_obscure2), icon: Icon(_obscure2 ? Icons.visibility_outlined : Icons.visibility_off_outlined)),
                validator: (v) => v != _password.text ? 'Passwords do not match' : null,
              ),
              const SizedBox(height: 10),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Checkbox(value: _accepted, onChanged: (v) => setState(() => _accepted = v ?? false)),
                Expanded(child: Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Wrap(children: [
                    Text('I agree to the ', style: TextStyle(color: isDark ? AppColors.textLightMuted : AppColors.textMuted, fontSize: 13)),
                    GestureDetector(onTap: _showTerms, child: const Text('Terms of Service', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 13, decoration: TextDecoration.underline))),
                    Text(' and ', style: TextStyle(color: isDark ? AppColors.textLightMuted : AppColors.textMuted, fontSize: 13)),
                    GestureDetector(onTap: _showPrivacy, child: const Text('Privacy Policy', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 13, decoration: TextDecoration.underline))),
                    Text('.', style: TextStyle(color: isDark ? AppColors.textLightMuted : AppColors.textMuted, fontSize: 13)),
                  ]),
                )),
              ]),
              const SizedBox(height: 16),
              PrimaryButton(label: 'Create account', loading: _loading, onPressed: _register),
              const SizedBox(height: 14),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text('Already have an account? ', style: TextStyle(color: isDark ? AppColors.textLightMuted : AppColors.textMuted)),
                TextButton(onPressed: () => context.go('/login'), child: const Text('Sign in')),
              ]),
            ]),
          ),
        ),
      ),
    );
  }

  void _showTerms() { _showDoc('Terms of Service', 'Novel IQ is provided by BIOSANCT (SMC-PRIVATE) LIMITED for research decision support. By using the platform you agree to use it lawfully, protect confidential information, and understand that AI-generated outputs are preliminary indicators and not legal advice or patentability guarantees. You are responsible for the content you upload and for obtaining rights to use it.'); }
  void _showPrivacy() { _showDoc('Privacy Policy', 'Novel IQ stores account and research metadata in Firebase services. Uploaded documents are stored in Firebase Storage and access is restricted by authentication and security rules. Do not upload content you are not authorised to share. We do not sell personal data. AI analysis features, when connected, should process data through controlled backend services. Contact BIOSANCT for data access or deletion requests.'); }
  void _showDoc(String title, String body) {
    showDialog(context: context, builder: (c) => AlertDialog(title: Text(title), content: SingleChildScrollView(child: Text(body, style: const TextStyle(height: 1.5))), actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('Close'))]));
  }
}

