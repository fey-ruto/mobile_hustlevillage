import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class AuthService {
  // Use getters so instances are resolved after Firebase.initializeApp()
  FirebaseAuth      get _auth      => FirebaseAuth.instance;
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  // ── Current user ──────────────────────────────────────────────────────
  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ── Sign In ───────────────────────────────────────────────────────────
  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email:    email.trim(),
      password: password.trim(),
    );
  }

  // ── Register ──────────────────────────────────────────────────────────
  Future<UserCredential> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String role,
    String phone      = '',
    String university = '',
  }) async {
    // Create auth account
    final credential = await _auth.createUserWithEmailAndPassword(
      email:    email.trim(),
      password: password.trim(),
    );

    // Update display name
    await credential.user?.updateDisplayName('$firstName $lastName');

    // Save user data to Firestore
    try {
      await _firestore
          .collection('users')
          .doc(credential.user!.uid)
          .set({
        'uid':        credential.user!.uid,
        'firstName':  firstName.trim(),
        'lastName':   lastName.trim(),
        'fullName':   '$firstName $lastName'.trim(),
        'email':      email.trim(),
        'phone':      phone.trim(),
        'role':       role,
        'verified':   false,
        'rating':     0.0,
        'reviews':    0,
        'services':   0,
        'completed':  0,
        'earned':     0,
        'university': university.trim().isNotEmpty ? university.trim() : 'Ashesi University',
        'createdAt':  FieldValue.serverTimestamp(),
      });
    } catch (e, stack) {
      debugPrint('❌ [AuthService] Firestore write failed: $e');
      debugPrint('❌ [AuthService] Stack: $stack');
      // Rollback: remove the auth account so user can try again cleanly
      try { await credential.user?.delete(); } catch (_) {}
      rethrow;
    }

    return credential;
  }

  // ── Sign Out ──────────────────────────────────────────────────────────
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // ── Get user data from Firestore ──────────────────────────────────────
  Future<Map<String, dynamic>?> getUserData(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    return doc.exists ? doc.data() : null;
  }

  // ── Live user data stream ─────────────────────────────────────────────
  Stream<Map<String, dynamic>?> userDataStream(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((doc) => doc.exists ? doc.data() : null);
  }

  // ── Update profile ────────────────────────────────────────────────────
  Future<void> updateProfile(String uid, Map<String, dynamic> data) async {
    await _firestore.collection('users').doc(uid).update(data);
    final user = _auth.currentUser;
    if (user != null && data.containsKey('fullName')) {
      await user.updateDisplayName(data['fullName'] as String);
    }
  }

  // ── Reset Password ────────────────────────────────────────────────────
  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }
}