import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/providers.dart';
import '../../../core/theme/app_colors.dart';
import 'splash_screen.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});
  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  final _pages = const [
    _OnbPage(
      icon: Icons.auto_awesome_rounded,
      accent: AppColors.primary,
      title: 'Discover Innovation',
      body: 'Transform your research into structured insight. Novel IQ helps you capture projects, organise documents, and prepare your work for intelligent analysis.',
    ),
    _OnbPage(
      icon: Icons.travel_explore_rounded,
      accent: AppColors.secondary,
      title: 'Explore Prior Art',
      body: 'Surface relevant patents and publications, compare technical features, and understand where your work overlaps with existing knowledge.',
    ),
    _OnbPage(
      icon: Icons.verified_outlined,
      accent: AppColors.highlight,
      title: 'Assess Novelty',
      body: 'Receive preliminary, evidence-based novelty indicators and structured invention assessment reports — designed to support, not replace, expert review.',
    ),
  ];

  Future<void> _finish() async {
    await markOnboardingSeen();
    ref.invalidate(onboardingSeenProvider);
    if (mounted) context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? AppColors.bgDark : Colors.white,
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 12, 0),
            child: Row(children: [
              const NovelIqLogo(size: 38, showWordmark: true),
              const Spacer(),
              if (_index < 2)
                TextButton(onPressed: _finish, child: const Text('Skip')),
            ]),
          ),
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: _pages.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (context, i) {
                final p = _pages[i];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Container(
                      width: 220, height: 220,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(colors: [p.accent.withValues(alpha: 0.22), p.accent.withValues(alpha: 0.02)]),
                      ),
                      child: Stack(alignment: Alignment.center, children: [
                        Container(width: 150, height: 150, decoration: BoxDecoration(borderRadius: BorderRadius.circular(36), color: isDark ? AppColors.surfaceDark : const Color(0xFFF0F7FA), border: Border.all(color: p.accent.withValues(alpha: 0.25)))),
                        Icon(p.icon, size: 72, color: p.accent),
                        Positioned(top: 24, right: 24, child: _Dot(color: AppColors.secondary)),
                        Positioned(bottom: 30, left: 20, child: _Dot(color: AppColors.primary)),
                        Positioned(top: 50, left: 18, child: _Dot(color: AppColors.highlight, size: 8)),
                      ]),
                    ),
                    const SizedBox(height: 40),
                    Text(p.title, textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 16),
                    Text(p.body, textAlign: TextAlign.center, style: TextStyle(fontSize: 15, height: 1.7, color: isDark ? AppColors.textLightMuted : AppColors.textMuted)),
                  ]),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 0, 28, 24),
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(_pages.length, (i) {
                final active = i == _index;
                return AnimatedContainer(duration: const Duration(milliseconds: 220), margin: const EdgeInsets.symmetric(horizontal: 4), height: 8, width: active ? 28 : 8, decoration: BoxDecoration(color: active ? AppColors.primary : (isDark ? AppColors.borderDark : const Color(0xFFD3DCE8)), borderRadius: BorderRadius.circular(999)));
              })),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity, height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    if (_index < 2) { _controller.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut); }
                    else { _finish(); }
                  },
                  child: Text(_index < 2 ? 'Continue' : 'Get Started'),
                ),
              ),
              const SizedBox(height: 10),
              Text('Preliminary AI decision support. Not legal advice.', style: TextStyle(fontSize: 11, color: isDark ? AppColors.textLightMuted.withValues(alpha: 0.7) : AppColors.textMuted)),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _OnbPage {
  final IconData icon; final Color accent; final String title; final String body;
  const _OnbPage({required this.icon, required this.accent, required this.title, required this.body});
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color, this.size = 12});
  final Color color; final double size;
  @override
  Widget build(BuildContext context) => Container(width: size, height: size, decoration: BoxDecoration(color: color, shape: BoxShape.circle, boxShadow: [BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 8)]));
}
