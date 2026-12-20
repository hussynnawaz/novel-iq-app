import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/providers.dart';
import '../../../core/theme/app_colors.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});
  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _next();
  }

  Future<void> _next() async {
    await Future.delayed(const Duration(milliseconds: 1600));
    if (!mounted) return;
    final seen = await ref.read(onboardingSeenProvider.future);
    final user = ref.read(authServiceProvider).currentUser;
    if (!mounted) return;
    if (!seen) {
      context.go('/onboarding');
      return;
    }
    if (user == null) {
      context.go('/login');
      return;
    }
    if (!user.emailVerified) {
      context.go('/verify-email');
      return;
    }
    context.go('/app/dashboard');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.darkHeroGradient),
        child: SafeArea(
          child: Stack(children: [
            Positioned(top: -80, right: -60, child: _Glow(color: AppColors.primary.withValues(alpha: 0.18), size: 260)),
            Positioned(bottom: 120, left: -40, child: _Glow(color: AppColors.highlight.withValues(alpha: 0.12), size: 220)),
            Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const _LogoMark(size: 96),
                const SizedBox(height: 24),
                const Text('NOVEL IQ', style: TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w800, letterSpacing: 4)),
                const SizedBox(height: 10),
                Text('From Research to Innovation', style: TextStyle(color: AppColors.primary.withValues(alpha: 0.95), fontSize: 14, fontWeight: FontWeight.w500, letterSpacing: 0.8)),
                const SizedBox(height: 28),
                const SizedBox(width: 28, height: 28, child: CircularProgressIndicator(strokeWidth: 2.4, color: AppColors.primary)),
              ]),
            ),
            Positioned(
              left: 0, right: 0, bottom: 28,
              child: Column(children: [
                Text('BIOSANCT (SMC-PRIVATE) LIMITED', style: TextStyle(color: Colors.white.withValues(alpha: 0.45), fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 1.6)),
                const SizedBox(height: 4),
                Text('AI Research-to-Patent Discovery Platform', style: TextStyle(color: Colors.white.withValues(alpha: 0.28), fontSize: 10)),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.color, required this.size});
  final Color color; final double size;
  @override
  Widget build(BuildContext context) {
    return Container(width: size, height: size, decoration: BoxDecoration(shape: BoxShape.circle, color: color, boxShadow: [BoxShadow(color: color, blurRadius: 80, spreadRadius: 30)]));
  }
}

class _LogoMark extends StatelessWidget {
  const _LogoMark({required this.size});
  final double size;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.28),
        gradient: const LinearGradient(colors: [Color(0xFF0F2442), Color(0xFF132A46)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.5), width: 1.2),
        boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.25), blurRadius: 30, spreadRadius: 2)],
      ),
      child: CustomPaint(painter: _LogoPainter()),
    );
  }
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.width * 0.28;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.032
      ..shader = const LinearGradient(colors: [AppColors.primary, AppColors.highlight]).createShader(Rect.fromCircle(center: center, radius: r));

    // Outer hexagon-like discovery shape
    final path = Path();
    for (int i = 0; i < 6; i++) {
      final angle = (3.14159 / 180) * (60 * i - 90);
      final p = Offset(center.dx + r * 1.15 * cos(angle), center.dy + r * 1.15 * sin(angle));
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);

    // Inner bulb/node
    final bulbPaint = Paint()..style = PaintingStyle.stroke..strokeWidth = size.width * 0.03..color = Colors.white.withValues(alpha: 0.95);
    canvas.drawCircle(Offset(center.dx, center.dy - r * 0.1), r * 0.45, bulbPaint);
    // filament
    final fil = Paint()..style = PaintingStyle.stroke..strokeWidth = size.width * 0.024..color = AppColors.primary;
    canvas.drawLine(Offset(center.dx - r * 0.18, center.dy + r * 0.05), Offset(center.dx + r * 0.18, center.dy + r * 0.05), fil);
    canvas.drawLine(Offset(center.dx - r * 0.14, center.dy + r * 0.16), Offset(center.dx + r * 0.14, center.dy + r * 0.16), fil);
    // base
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(center.dx, center.dy + r * 0.42), width: r * 0.45, height: r * 0.22), const Radius.circular(2)), Paint()..color = Colors.white.withValues(alpha: 0.9));
    // nodes
    final nodePaint = Paint()..color = AppColors.primary;
    for (final pt in [Offset(center.dx, center.dy - r * 0.72), Offset(center.dx + r * 0.75, center.dy + r * 0.25), Offset(center.dx - r * 0.75, center.dy + r * 0.25)]) {
      canvas.drawCircle(pt, size.width * 0.022, nodePaint);
      canvas.drawLine(center, pt, Paint()..color = AppColors.primary.withValues(alpha: 0.35)..strokeWidth = size.width * 0.018);
    }
    canvas.drawCircle(Offset(center.dx, center.dy - r * 0.72), size.width * 0.036, Paint()..color = AppColors.highlight);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Expose logo for reuse
class NovelIqLogo extends StatelessWidget {
  const NovelIqLogo({super.key, this.size = 64, this.showWordmark = true, this.light = false});
  final double size; final bool showWordmark; final bool light;
  @override
  Widget build(BuildContext context) {
    final textColor = light ? Colors.white : (Theme.of(context).brightness == Brightness.dark ? Colors.white : AppColors.textDark);
    return Row(mainAxisSize: MainAxisSize.min, children: [
      _LogoMark(size: size),
      if (showWordmark) ...[
        SizedBox(width: size * 0.28),
        Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Text('NOVEL IQ', style: TextStyle(color: textColor, fontSize: size * 0.34, fontWeight: FontWeight.w800, letterSpacing: 2.5)),
          SizedBox(height: size * 0.04),
          Text('From Research to Innovation', style: TextStyle(color: AppColors.primary, fontSize: size * 0.145, fontWeight: FontWeight.w500)),
        ])
      ]
    ]);
  }
}

// helper
double cos(double x) => math.cos(x);
double sin(double x) => math.sin(x);


