import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/services/push_service.dart';
import '../data/models/login_identity.dart';
import '../data/models/user_model.dart';

abstract class AuthState {}

class AuthInitial extends AuthState {}

/// No session on this device: the login screen belongs here.
class AuthSignedOut extends AuthState {}

class AuthLoading extends AuthState {}

class AuthAuthenticated extends AuthState {
  final UserModel user;

  AuthAuthenticated(this.user);
}

class AuthError extends AuthState {
  final String message;

  AuthError(this.message);
}

class AuthCubit extends Cubit<AuthState> {
  final FirebaseAuth? _authOverride;
  final FirebaseFirestore? _firestoreOverride;

  AuthCubit({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _authOverride = auth,
      _firestoreOverride = firestore,
      super(AuthInitial());

  // Resolved on first use so the cubit can be built before Firebase starts.
  FirebaseAuth get _auth => _authOverride ?? FirebaseAuth.instance;
  FirebaseFirestore get _firestore =>
      _firestoreOverride ?? FirebaseFirestore.instance;

  static const int minPinLength = 6;

  /// A signed-in Firebase user survives a restart; load their membership so
  /// the app does not ask for the PIN again.
  Future<void> restoreSession() async {
    final current = _auth.currentUser;
    final email = current?.email;
    if (email == null) {
      emit(AuthSignedOut());
      return;
    }
    try {
      final doc = await _firestore.collection('users').doc(email).get();
      if (!doc.exists) {
        await _auth.signOut();
        emit(AuthSignedOut());
        return;
      }
      emit(AuthAuthenticated(UserModel.fromMap(doc.id, doc.data()!)));
      await _registerDevice();
    } catch (_) {
      // Offline or a rules error: the login screen, not a splash forever.
      emit(AuthSignedOut());
    }
  }

  /// Signs in with the derived email and the PIN.
  ///
  /// The app never creates an account: if the account does not exist, the
  /// leader has not added this person yet and the screen says so. Otherwise
  /// anyone who knew a member's name could claim that account with a PIN of
  /// their choosing.
  Future<void> loginWithNameAndPin({
    required String name,
    required String pin,
  }) async {
    final email = LoginIdentity.emailForName(name);
    if (email == null) {
      emit(
        AuthError('Use Latin letters for your name, for example "Ahmed Ali".'),
      );
      return;
    }
    final password = pin.trim();
    if (password.length < minPinLength) {
      emit(AuthError('The PIN must be at least $minPinLength digits.'));
      return;
    }

    emit(AuthLoading());
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      final doc = await _firestore.collection('users').doc(email).get();
      if (!doc.exists) {
        await _auth.signOut();
        emit(
          AuthError(
            'No membership for "$name" yet. Ask the team leader to add you.',
          ),
        );
        return;
      }
      emit(AuthAuthenticated(UserModel.fromMap(doc.id, doc.data()!)));
      await _registerDevice();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found' || e.code == 'invalid-credential') {
        emit(
          AuthError(
            'No account for "$name" yet. Ask the team leader to add you.',
          ),
        );
        return;
      }
      emit(AuthError(_messageFor(e)));
    } catch (e) {
      emit(AuthError('Login failed: $e'));
    }
  }

  String _messageFor(FirebaseAuthException e) {
    switch (e.code) {
      case 'wrong-password':
      case 'invalid-credential':
      case 'invalid-login-credentials':
        return 'Wrong PIN.';
      case 'network-request-failed':
        return 'No connection. Try again.';
      case 'too-many-requests':
        return 'Too many attempts. Wait a moment and try again.';
      case 'weak-password':
        return 'The PIN must be at least $minPinLength digits.';
      default:
        return 'Login failed: ${e.message ?? e.code}';
    }
  }

  /// Keeps the member's document holding the current device token, so a push
  /// reaches this phone. Silently skipped when messaging is unavailable.
  Future<void> _registerDevice() async {
    final token = await PushService.token();
    if (token == null) return;
    try {
      await updateFcmToken(token);
    } catch (_) {
      // A rules error or offline; the token is retried on the next sign-in.
    }
  }

  /// Writes the device token to the member's private document, where the
  /// roster cannot read it and the Worker can, through the Admin SDK.
  Future<void> updateFcmToken(String token) async {
    final current = state;
    if (current is! AuthAuthenticated) return;
    await _firestore
        .collection('users')
        .doc(current.user.id)
        .collection('private')
        .doc('push')
        .set({
          'fcmToken': token,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
  }

  /// Re-reads the member document, so a cleared change-PIN flag takes effect
  /// without signing out.
  Future<void> reloadMember() async {
    final current = state;
    if (current is! AuthAuthenticated) return;
    try {
      final doc = await _firestore
          .collection('users')
          .doc(current.user.id)
          .get();
      if (!doc.exists) return;
      emit(AuthAuthenticated(UserModel.fromMap(doc.id, doc.data()!)));
    } catch (_) {
      // Offline: the screen stays where it is.
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    emit(AuthSignedOut());
  }
}
