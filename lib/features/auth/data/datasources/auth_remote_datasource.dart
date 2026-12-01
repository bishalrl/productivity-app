import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:mydays/core/constants/app_constants.dart';
import 'package:mydays/core/errors/exceptions.dart';
import 'package:mydays/features/auth/data/models/app_user_model.dart';

abstract class AuthRemoteDataSource {
  Stream<AppUserModel?> watchAuthState();
  AppUserModel? get currentUser;
  Future<AppUserModel> signIn({required String email, required String password});
  Future<AppUserModel> signUp({required String email, required String password});
  Future<void> signOut();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl({
    fb.FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? fb.FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final fb.FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  @override
  Stream<AppUserModel?> watchAuthState() {
    return _auth.authStateChanges().map((user) {
      if (user == null) return null;
      return AppUserModel.fromFirebase(user);
    });
  }

  @override
  AppUserModel? get currentUser {
    final user = _auth.currentUser;
    if (user == null) return null;
    return AppUserModel.fromFirebase(user);
  }

  @override
  Future<AppUserModel> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw AuthException('Sign in succeeded but no user was returned.');
      }
      final model = AppUserModel.fromFirebase(user);
      await _ensureUserProfile(model);
      return model;
    } on fb.FirebaseAuthException catch (e) {
      throw AuthException(_mapAuthCode(e.code));
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('Sign in failed: $e');
    }
  }

  @override
  Future<AppUserModel> signUp({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw AuthException('Sign up succeeded but no user was returned.');
      }
      final model = AppUserModel.fromFirebase(user);
      await _ensureUserProfile(model);
      return model;
    } on fb.FirebaseAuthException catch (e) {
      throw AuthException(_mapAuthCode(e.code));
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('Sign up failed: $e');
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw AuthException('Sign out failed: $e');
    }
  }

  Future<void> _ensureUserProfile(AppUserModel user) async {
    final doc = _firestore.collection('users').doc(user.id);
    final snapshot = await doc.get();
    if (snapshot.exists) return;

    await doc.set({
      ...user.toFirestoreProfile(timezone: AppConstants.defaultTimezone),
      'createdAt': DateTime.now().toUtc().toIso8601String(),
    });
  }

  String _mapAuthCode(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'email-already-in-use':
        return 'An account already exists for that email.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'too-many-requests':
        return 'Too many attempts. Try again later.';
      case 'network-request-failed':
        return 'Network error. Check your connection.';
      default:
        return 'Authentication failed ($code).';
    }
  }
}
