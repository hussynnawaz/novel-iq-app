import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_user.dart';
import '../models/research_project.dart';
import '../models/research_document.dart';
import '../models/analysis_models.dart';
import '../services/firebase/auth_service.dart';
import '../services/firebase/db_service.dart';
import '../services/firebase/cloudinary_service.dart';
import '../services/ai/ai_service.dart';

final firebaseAuthProvider = Provider<FirebaseAuth>((ref) => FirebaseAuth.instance);
final firestoreProvider = Provider<FirebaseFirestore>((ref) => FirebaseFirestore.instance);
final cloudinaryProvider = Provider<CloudinaryService>((ref) => CloudinaryService());

final authServiceProvider = Provider<AuthService>((ref) => AuthService(ref.watch(firebaseAuthProvider), ref.watch(firestoreProvider)));
final dbServiceProvider = Provider<DbService>((ref) => DbService(ref.watch(firestoreProvider), ref.watch(cloudinaryProvider)));
final aiServiceProvider = Provider<AiAnalysisService>((ref) => DemoAiAnalysisService(ref.watch(dbServiceProvider), ref.watch(firestoreProvider)));

final authStateProvider = StreamProvider<User?>((ref) => ref.watch(authServiceProvider).authStateChanges());

final userProfileProvider = StreamProvider<AppUser?>((ref) {
  final auth = ref.watch(authStateProvider).valueOrNull;
  if (auth == null) return const Stream.empty();
  return ref.watch(authServiceProvider).watchUserProfile(auth.uid);
});

final projectsProvider = StreamProvider<List<ResearchProject>>((ref) {
  final uid = ref.watch(authStateProvider).valueOrNull?.uid;
  if (uid == null) return const Stream.empty();
  return ref.watch(dbServiceProvider).watchProjects(uid);
});

final documentsProvider = StreamProvider.family<List<ResearchDocument>, String?>((ref, projectId) {
  final uid = ref.watch(authStateProvider).valueOrNull?.uid;
  if (uid == null) return const Stream.empty();
  return ref.watch(dbServiceProvider).watchDocumentsForOwner(uid, projectId: projectId);
});

final analysesProvider = StreamProvider<List<AnalysisRecord>>((ref) {
  final uid = ref.watch(authStateProvider).valueOrNull?.uid;
  if (uid == null) return const Stream.empty();
  return ref.watch(dbServiceProvider).watchAnalyses(uid);
});

final analysisProvider = StreamProvider.family<AnalysisRecord?, String>((ref, id) {
  return ref.watch(dbServiceProvider).watchAnalysis(id);
});

final notificationsProvider = StreamProvider<List<AppNotification>>((ref) {
  final uid = ref.watch(authStateProvider).valueOrNull?.uid;
  if (uid == null) return const Stream.empty();
  return ref.watch(dbServiceProvider).watchNotifications(uid);
});

final reportsProvider = StreamProvider<List<ReportRecord>>((ref) {
  final uid = ref.watch(authStateProvider).valueOrNull?.uid;
  if (uid == null) return const Stream.empty();
  return ref.watch(dbServiceProvider).watchReports(uid);
});

class ThemeController extends StateNotifier<ThemeMode> {
  ThemeController() : super(ThemeMode.system) { _load(); }
  static const _key = 'noveliq_theme_mode';
  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final v = prefs.getString(_key);
    switch (v) {
      case 'light': state = ThemeMode.light; break;
      case 'dark': state = ThemeMode.dark; break;
      default: state = ThemeMode.system;
    }
  }
  Future<void> setMode(ThemeMode mode) async {
    state = mode;
    final prefs = await SharedPreferences.getInstance();
    final v = switch (mode) { ThemeMode.light => 'light', ThemeMode.dark => 'dark', ThemeMode.system => 'system' };
    await prefs.setString(_key, v);
  }
}

final themeControllerProvider = StateNotifierProvider<ThemeController, ThemeMode>((ref) => ThemeController());

final onboardingSeenProvider = FutureProvider<bool>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool('noveliq_onboarding_seen') ?? false;
});

Future<void> markOnboardingSeen() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool('noveliq_onboarding_seen', true);
}
