import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/config/app_config_model.dart';
import '../../auth/data/models/login_identity.dart';
import '../../auth/data/models/user_model.dart';

/// The team roster, used to resolve names, assign tasks and pick reviewers.
class MembersCubit extends Cubit<List<UserModel>> {
  final FirebaseFirestore? _firestoreOverride;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;

  MembersCubit({FirebaseFirestore? firestore})
    : _firestoreOverride = firestore,
      super(const []);

  FirebaseFirestore get _firestore =>
      _firestoreOverride ?? FirebaseFirestore.instance;

  void watch() {
    _sub?.cancel();
    _sub = _firestore
        .collection('users')
        .snapshots()
        .listen(
          (snap) => emit(
            snap.docs.map((d) => UserModel.fromMap(d.id, d.data())).toList(),
          ),
          onError: (_) {},
        );
  }

  UserModel? byId(String id) {
    for (final member in state) {
      if (member.id == id) return member;
    }
    return null;
  }

  String nameOf(String id) => byId(id)?.name ?? id;

  /// Creates the member's document. The document id is the email the member's
  /// name derives to, so their first sign-in finds it.
  Future<String> addMember({
    required String name,
    required UserRole role,
    required SubTeam subTeam,
  }) async {
    final email = LoginIdentity.emailForName(name);
    if (email == null) {
      throw ArgumentError('The name needs Latin letters.');
    }
    await _firestore
        .collection('users')
        .doc(email)
        .set(
          UserModel(
            id: email,
            name: name.trim(),
            role: role,
            subTeam: subTeam,
          ).toMap(),
        );
    return email;
  }

  Future<void> setRole(String id, UserRole role) async {
    if (role != UserRole.leader && isLastLeader(id)) {
      throw StateError('The last leader has to stay a leader.');
    }
    await _firestore.collection('users').doc(id).update({'role': role.name});
  }

  /// Removes a member's document, which is what makes them a member.
  ///
  /// The last leader cannot be removed: the team would be left with nobody
  /// able to hand out roles or channels.
  Future<void> removeMember(String id) async {
    final member = byId(id);
    if (member == null) return;
    if (member.role == UserRole.leader && leaderCount <= 1) {
      throw StateError('The last leader cannot be removed.');
    }
    await _firestore.collection('users').doc(id).delete();
  }

  /// How many leaders the team has right now.
  int get leaderCount => state.where((m) => m.role == UserRole.leader).length;

  /// True when [id] is the only leader left.
  bool isLastLeader(String id) {
    final member = byId(id);
    return member != null && member.role == UserRole.leader && leaderCount <= 1;
  }

  Future<void> saveNotificationPrefs(
    String id,
    UserNotificationPrefs prefs,
  ) async {
    await _firestore.collection('users').doc(id).update({
      'notificationPrefs': prefs.toMap(),
    });
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
