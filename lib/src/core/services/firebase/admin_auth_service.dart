import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

/// Tracks the signed-in Firebase user and whether they are listed in `/admins/{uid}`.
/// Firestore/Storage rules enforce the same check server-side; this only drives the UI.
class AdminAuthService extends GetxService {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  final user = Rxn<User>();
  final isAdmin = false.obs;
  final isChecking = true.obs;
  final error = ''.obs;

  StreamSubscription<User?>? _sub;

  @override
  void onInit() {
    super.onInit();
    _sub = _auth.authStateChanges().listen(_onUser);
  }

  Future<void> _onUser(User? u) async {
    user.value = u;
    isChecking.value = true;
    try {
      if (u == null) {
        isAdmin.value = false;
        return;
      }
      final doc = await _db.collection('admins').doc(u.uid).get();
      isAdmin.value = doc.exists;
      if (!doc.exists) {
        error.value = 'This account is not an admin.';
      }
    } catch (_) {
      isAdmin.value = false;
      error.value = 'Could not verify admin access.';
    } finally {
      isChecking.value = false;
    }
  }

  Future<void> signIn(String email, String password) async {
    error.value = '';
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      error.value = switch (e.code) {
        'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' => 'Incorrect email or password.',
        'too-many-requests' => 'Too many attempts. Try again later.',
        _ => 'Sign-in failed (${e.code}).',
      };
    }
  }

  Future<void> signOut() => _auth.signOut();

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }
}
