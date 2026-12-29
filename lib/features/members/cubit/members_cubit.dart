import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/config/app_config_model.dart';
import '../../auth/data/models/user_model.dart';

/// The team roster, used to resolve names, assign tasks and pick reviewers.
///
/// Reading and role changes only. Adding or removing a member goes through the
/// Worker, which owns the account behind the document.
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

  Future<void> setRole(String id, UserRole role) async {
    if (role != UserRole.leader && isLastLeader(id)) {
      throw StateError('The last leader has to stay a leader.');
    }
    await _firestore.collection('users').doc(id).update({'role': role.name});
  }

  /// Writes a person's permission overrides. A flag left out keeps the role
  /// default, which is why clearing an override removes the key rather than
  /// storing a value that only looks like the default.
  Future<void> setPermissions(
    String id,
    Map<PermissionFlag, PermissionScope> overrides,
  ) async {
    await _firestore.collection('users').doc(id).update({
      'permissions': {
        for (final entry in overrides.entries) entry.key.wire: entry.value.name,
      },
    });
  }

  /// How many leaders the team has right now.
  int get leaderCount => state.where((m) => m.role == UserRole.leader).length;

  /// True when [id] is the only leader left.
  bool isLastLeader(String id) {
    final member = byId(id);
    return member != null && member.role == UserRole.leader && leaderCount <= 1;
  }

  /// Hands back what a departing member still holds: the channels they led,
  /// and the work that was still open on them. Finished work keeps its name,
  /// so the history of what they did stays readable.
  Future<void> releaseWork(String memberId) async {
    final batch = _firestore.batch();
    final channels = await _firestore
        .collection('channels')
        .where('leadUserId', isEqualTo: memberId)
        .get();
    for (final doc in channels.docs) {
      batch.update(doc.reference, {'leadUserId': null});
    }
    final tasks = await _firestore
        .collection('tasks')
        .where('assignedTo', isEqualTo: memberId)
        .get();
    for (final doc in tasks.docs) {
      if (doc.data()['status'] == 'approved') continue;
      batch.update(doc.reference, {'assignedTo': ''});
    }
    if (channels.docs.isEmpty && tasks.docs.isEmpty) return;
    await batch.commit();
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
