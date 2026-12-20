import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/providers.dart';
import '../../features/onboarding/presentation/splash_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/presentation/forgot_password_screen.dart';
import '../../features/auth/presentation/verify_email_screen.dart';
import '../../features/dashboard/presentation/app_shell.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/projects/presentation/projects_screen.dart';
import '../../features/projects/presentation/project_form_screen.dart';
import '../../features/projects/presentation/project_detail_screen.dart';
import '../../features/documents/presentation/documents_screen.dart';
import '../../features/analyses/presentation/analyses_screen.dart';
import '../../features/analyses/presentation/analysis_submission_screen.dart';
import '../../features/analyses/presentation/analysis_detail_screen.dart';
import '../../features/patents/presentation/patents_screen.dart';
import '../../features/patents/presentation/patent_detail_screen.dart';
import '../../features/reports/presentation/reports_screen.dart';
import '../../features/reports/presentation/report_detail_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';

final _rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');
final _shellKey = GlobalKey<NavigatorState>(debugLabel: 'shell');

class RouterRefresh extends ChangeNotifier {
  RouterRefresh(Stream<dynamic> stream) { _sub = stream.asBroadcastStream().listen((_) => notifyListeners()); }
  late final StreamSubscription<dynamic> _sub;
  @override void dispose() { _sub.cancel(); super.dispose(); }
}

final routerProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authServiceProvider);
  final refresh = RouterRefresh(auth.authStateChanges());
  ref.onDispose(refresh.dispose);

  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) {
      final user = auth.currentUser;
      final loc = state.matchedLocation;
      final loggingIn = loc == '/login' || loc == '/register' || loc == '/forgot-password';
      final onSplash = loc == '/splash';
      final onOnboarding = loc == '/onboarding';
      final onVerify = loc == '/verify-email';

      // Let splash decide (it does async checks)
      if (onSplash) return null;

      if (user == null) {
        if (onOnboarding || loggingIn) return null;
        return '/login';
      }
      // signed in
      if (!user.emailVerified) {
        if (onVerify) return null;
        return '/verify-email';
      }
      if (loggingIn || onVerify || onOnboarding) return '/app/dashboard';
      if (loc == '/') return '/app/dashboard';
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (c, s) => const SplashScreen()),
      GoRoute(path: '/onboarding', builder: (c, s) => const OnboardingScreen()),
      GoRoute(path: '/login', builder: (c, s) => const LoginScreen()),
      GoRoute(path: '/register', builder: (c, s) => const RegisterScreen()),
      GoRoute(path: '/forgot-password', builder: (c, s) => const ForgotPasswordScreen()),
      GoRoute(path: '/verify-email', builder: (c, s) => const VerifyEmailScreen()),
      ShellRoute(
        navigatorKey: _shellKey,
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(path: '/app/dashboard', pageBuilder: (c, s) => const NoTransitionPage(child: DashboardScreen())),
          GoRoute(path: '/app/projects', pageBuilder: (c, s) => const NoTransitionPage(child: ProjectsScreen()), routes: [
            GoRoute(path: 'new', parentNavigatorKey: _rootKey, builder: (c, s) => const ProjectFormScreen()),
            GoRoute(path: ':id', parentNavigatorKey: _rootKey, builder: (c, s) => ProjectDetailScreen(projectId: s.pathParameters['id']!), routes: [
              GoRoute(path: 'edit', parentNavigatorKey: _rootKey, builder: (c, s) => ProjectFormScreen(projectId: s.pathParameters['id']!)),
            ]),
          ]),
          GoRoute(path: '/app/analyses', pageBuilder: (c, s) => const NoTransitionPage(child: AnalysesScreen()), routes: [
            GoRoute(path: 'new', parentNavigatorKey: _rootKey, builder: (c, s) => AnalysisSubmissionScreen(prefillProjectId: s.uri.queryParameters['projectId'])),
            GoRoute(path: ':id', parentNavigatorKey: _rootKey, builder: (c, s) => AnalysisDetailScreen(analysisId: s.pathParameters['id']!)),
          ]),
          GoRoute(path: '/app/patents', pageBuilder: (c, s) => const NoTransitionPage(child: PatentsScreen()), routes: [
            GoRoute(path: ':id', parentNavigatorKey: _rootKey, builder: (c, s) => PatentDetailScreen(patentId: s.pathParameters['id']!)),
          ]),
          GoRoute(path: '/app/profile', pageBuilder: (c, s) => const NoTransitionPage(child: ProfileScreen())),
        ],
      ),
      // Full-screen routes outside shell
      GoRoute(path: '/app/documents', parentNavigatorKey: _rootKey, builder: (c, s) => DocumentsScreen(projectId: s.uri.queryParameters['projectId'])),
      GoRoute(path: '/app/reports', parentNavigatorKey: _rootKey, builder: (c, s) => const ReportsScreen(), routes: [
        GoRoute(path: ':id', parentNavigatorKey: _rootKey, builder: (c, s) => ReportDetailScreen(reportId: s.pathParameters['id']!)),
      ]),
      GoRoute(path: '/app/notifications', parentNavigatorKey: _rootKey, builder: (c, s) => const NotificationsScreen()),
      GoRoute(path: '/app/settings', parentNavigatorKey: _rootKey, builder: (c, s) => const SettingsScreen()),
    ],
  );
});



