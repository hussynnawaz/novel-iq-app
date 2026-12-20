import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/app_user.dart';

class AuthService {
  AuthService(this._auth, this._db);
  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  Stream<User?> authStateChanges() => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<AppUser?> fetchUserProfile(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists || doc.data() == null) return null;
    return AppUser.fromMap(doc.data()!, doc.id);
  }

  Stream<AppUser?> watchUserProfile(String uid) {
    return _db.collection('users').doc(uid).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return AppUser.fromMap(doc.data()!, doc.id);
    });
  }

  Future<UserCredential> signIn({required String email, required String password}) async {
    final cred = await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
    // ensure user doc exists
    final doc = await _db.collection('users').doc(cred.user!.uid).get();
    if (!doc.exists) {
      await _ensureUserDoc(cred.user!, fullName: cred.user!.displayName ?? 'Novel IQ User', userType: 'Researcher');
    } else {
      await _db.collection('users').doc(cred.user!.uid).update({
        'emailVerified': cred.user!.emailVerified,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
    return cred;
  }

  Future<UserCredential> register({
    required String fullName,
    required String email,
    required String password,
    required String userType,
    String? institutionName,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(email: email.trim(), password: password);
    await cred.user!.updateDisplayName(fullName.trim());
    await _ensureUserDoc(cred.user!, fullName: fullName.trim(), userType: userType, institutionName: institutionName?.trim());
    await cred.user!.sendEmailVerification();
    return cred;
  }

  Future<void> _ensureUserDoc(User user, {required String fullName, required String userType, String? institutionName}) async {
    final ref = _db.collection('users').doc(user.uid);
    final existing = await ref.get();
    final data = {
      'uid': user.uid,
      'fullName': fullName,
      'email': user.email ?? '',
      'photoURL': user.photoURL,
      'userType': userType,
      'institutionId': null,
      'institutionName': (institutionName != null && institutionName.isNotEmpty) ? institutionName : null,
      'role': 'user',
      'emailVerified': user.emailVerified,
      'onboardingCompleted': existing.data()?['onboardingCompleted'] ?? false,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (!existing.exists) {
      data['createdAt'] = FieldValue.serverTimestamp();
      await ref.set(data);
    } else {
      await ref.set(data, SetOptions(merge: true));
    }
  }

  Future<void> sendPasswordReset(String email) => _auth.sendPasswordResetEmail(email: email.trim());

  Future<void> sendEmailVerification() async {
    final user = _auth.currentUser;
    if (user != null && !user.emailVerified) {
      await user.sendEmailVerification();
    }
  }

  Future<void> reloadCurrentUser() async => _auth.currentUser?.reload();

  Future<void> signOut() => _auth.signOut();

  Future<void> updateProfile({String? fullName, String? userType, String? institutionName, String? photoURL}) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Not signed in');
    final updates = <String, dynamic>{'updatedAt': FieldValue.serverTimestamp()};
    if (fullName != null) { updates['fullName'] = fullName.trim(); await user.updateDisplayName(fullName.trim()); }
    if (userType != null) updates['userType'] = userType;
    if (institutionName != null) updates['institutionName'] = institutionName.trim().isEmpty ? null : institutionName.trim();
    if (photoURL != null) { updates['photoURL'] = photoURL; await user.updatePhotoURL(photoURL); }
    await _db.collection('users').doc(user.uid).set(updates, SetOptions(merge: true));
  }

  Future<void> markOnboardingComplete() async {
    final user = _auth.currentUser;
    if (user == null) return;
    await _db.collection('users').doc(user.uid).set({'onboardingCompleted': true, 'updatedAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));
  }

  Future<void> syncEmailVerified() async {
    final user = _auth.currentUser;
    if (user == null) return;
    await user.reload();
    final refreshed = _auth.currentUser;
    if (refreshed != null) {
      await _db.collection('users').doc(refreshed.uid).set({'emailVerified': refreshed.emailVerified, 'updatedAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));
    }
  }

  static String friendlyError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email': return 'The email address is not valid.';
      case 'user-disabled': return 'This account has been disabled. Please contact support.';
      case 'user-not-found': return 'No account was found for this email address.';
      case 'wrong-password':
      case 'invalid-credential': return 'Incorrect email or password.';
      case 'email-already-in-use': return 'An account with this email already exists.';
      case 'weak-password': return 'Please choose a stronger password (at least 6 characters).';
      case 'too-many-requests': return 'Too many attempts. Please wait a moment and try again.';
      case 'network-request-failed': return 'Network error. Please check your connection and try again.';
      case 'operation-not-allowed': return 'Email/password sign-in is not enabled for this project.';
      default: return 'Authentication failed. Please try again.';
    }
  }
}

