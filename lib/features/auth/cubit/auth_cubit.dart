import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/models/user_model.dart';

abstract class AuthState {}

class AuthInitial extends AuthState {}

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
  final FirebaseFirestore _firestore;

  AuthCubit({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      super(AuthInitial());

  String _hashPin(String pin) =>
      sha256.convert(utf8.encode(pin.trim())).toString();

  Future<void> loginWithPin({
    required String userId,
    required String pin,
  }) async {
    try {
      emit(AuthLoading());
      final doc = await _firestore.collection('users').doc(userId).get();
      if (!doc.exists || doc.data() == null) {
        emit(AuthError('User not found.'));
        return;
      }
      final user = UserModel.fromMap(doc.id, doc.data()!);
      if (user.pinHash != _hashPin(pin)) {
        emit(AuthError('Invalid PIN.'));
        return;
      }
      emit(AuthAuthenticated(user));
    } catch (e) {
      emit(AuthError('Login failed: $e'));
    }
  }

  Future<void> updateFcmToken(String userId, String token) async {
    await _firestore.collection('users').doc(userId).update({
      'fcmToken': token,
    });
  }

  void logout() => emit(AuthInitial());
}
