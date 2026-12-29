import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/i18n/strings.dart';

import '../../../core/policies/policy_engine.dart';
import '../../../core/services/audit_service.dart';
import '../data/channel_path.dart';
import '../data/channel_tree.dart';
import '../data/models/channel_model.dart';

abstract class ChannelFeedState {}

class ChannelFeedLoading extends ChannelFeedState {}

class ChannelFeedLoaded extends ChannelFeedState {
  final List<ChannelModel> channels;
  final List<Map<String, dynamic>> entries;
  final bool voicesOnly;

  ChannelFeedLoaded({
    required this.channels,
    required this.entries,
    this.voicesOnly = false,
  });
}

class ChannelFeedError extends ChannelFeedState {
  final MessageText message;

  ChannelFeedError(this.message);
}

class ChannelFeedCubit extends Cubit<ChannelFeedState> {
  final FirebaseFirestore? _firestoreOverride;
  final AuditService _auditService;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _channelsSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _entriesSub;

  List<ChannelModel> _channels = const [];
  List<Map<String, dynamic>> _entries = const [];
  bool _voicesOnly = false;

  ChannelFeedCubit({FirebaseFirestore? firestore, AuditService? auditService})
    : _firestoreOverride = firestore,
      _auditService = auditService ?? AuditService(firestore: firestore),
      super(ChannelFeedLoading());

  FirebaseFirestore get _firestore =>
      _firestoreOverride ?? FirebaseFirestore.instance;

  void watchChannels() {
    _channelsSub?.cancel();
    _channelsSub = _firestore.collection('channels').snapshots().listen(
      (snap) {
        _channels = snap.docs
            .map((d) => ChannelModel.fromMap(d.id, d.data()))
            .toList();
        emit(
          ChannelFeedLoaded(
            channels: _channels,
            entries: _entries,
            voicesOnly: _voicesOnly,
          ),
        );
      },
      onError: (e) => emit(ChannelFeedError((s) => s.channelsSyncError('$e'))),
    );
  }

  void watchChannelTree(String rootChannelId, {bool voicesOnly = false}) {
    _voicesOnly = voicesOnly;
    _entriesSub?.cancel();

    _entriesSub = _firestore
        .collection('reports')
        .where('channelPath', arrayContains: rootChannelId)
        .snapshots()
        .listen(
          (snap) {
            _entries = snap.docs
                .map((d) => {'id': d.id, ...d.data()})
                .where(
                  (e) =>
                      !_voicesOnly ||
                      e['entryType'] == 'voice' ||
                      (e['fieldKinds'] is Map &&
                          (e['fieldKinds'] as Map).values.contains('voice')),
                )
                .toList();
            emit(
              ChannelFeedLoaded(
                channels: _channels,
                entries: _entries,
                voicesOnly: _voicesOnly,
              ),
            );
          },
          onError: (e) =>
              emit(ChannelFeedError((s) => s.reportsSyncError('$e'))),
        );
  }

  Future<void> createChannel({
    required ChannelModel channel,
    required String actorId,
    required String actorName,
    required bool isLeader,
    bool isSubLead = false,
  }) async {
    if (!PolicyEngine.canCreateChannel(
      isLeader: isLeader,
      isSubLead: isSubLead,
    )) {
      emit(ChannelFeedError((s) => s.channelCreateNotAllowed));
      return;
    }
    try {
      final ref = await _firestore.collection('channels').add(channel.toMap());
      await _auditService.logChange(
        actorId: actorId,
        actorName: actorName,
        action: 'createChannel',
        target: 'channels/${ref.id}',
        before: const {},
        after: channel.toMap(),
      );
    } catch (e) {
      emit(ChannelFeedError((s) => s.channelCreateFailed('$e')));
    }
  }

  /// Creates a channel, or saves the edits to one that already exists.
  ///
  /// Only a leader reaches this from the management screens; the rules repeat
  /// the check so a stale screen cannot write anyway.
  Future<String?> saveChannel({
    required ChannelModel channel,
    required String actorId,
    required String actorName,
    required bool isLeader,
    bool isSubLead = false,
  }) async {
    // A sub-lead may add a sub-section; editing and deleting an existing one
    // is still the leader's.
    if (!isLeader && !(isSubLead && channel.id.isEmpty)) {
      emit(ChannelFeedError((s) => s.channelChangeNotAllowed));
      return null;
    }
    final name = channel.name.trim();
    if (name.isEmpty) {
      emit(ChannelFeedError((s) => s.channelNameRequired));
      return null;
    }
    try {
      final existing = channel.id.isEmpty
          ? null
          : await _firestore.collection('channels').doc(channel.id).get();
      final before = existing?.data() ?? const <String, dynamic>{};
      final data = {
        ...channel.toMap(),
        'name': name,
      };
      if (existing == null) {
        final ref = _firestore.collection('channels').doc();
        await ref.set({
          ...data,
          'path': channelPathFor(id: ref.id, parent: _parentOf(channel)),
        });
        await _auditService.logChange(
          actorId: actorId,
          actorName: actorName,
          action: 'createChannel',
          target: 'channels/${ref.id}',
          before: const {},
          after: data,
        );
        return ref.id;
      }
      await existing.reference.update({
        ...data,
        'path': channelPathFor(id: channel.id, parent: _parentOf(channel)),
      });
      await _auditService.logChange(
        actorId: actorId,
        actorName: actorName,
        action: 'editChannel',
        target: 'channels/${channel.id}',
        before: before,
        after: data,
      );
      return channel.id;
    } catch (e) {
      emit(ChannelFeedError((s) => s.channelSaveFailed('$e')));
      return null;
    }
  }

  ChannelModel? _parentOf(ChannelModel channel) {
    final parentId = channel.parentId;
    if (parentId == null || parentId.isEmpty) return null;
    for (final candidate in _channels) {
      if (candidate.id == parentId) return candidate;
    }
    return null;
  }

  /// Hands the channel to a member, or takes it away when [leadUserId] is
  /// null. Only a leader does this.
  Future<void> setChannelLead({
    required ChannelModel channel,
    required String? leadUserId,
    required String actorId,
    required String actorName,
    required bool isLeader,
  }) async {
    if (!isLeader) {
      emit(ChannelFeedError((s) => s.channelLeadNotAllowed));
      return;
    }
    try {
      await _firestore.collection('channels').doc(channel.id).update({
        'leadUserId': leadUserId,
      });
      await _auditService.logChange(
        actorId: actorId,
        actorName: actorName,
        action: 'setChannelLead',
        target: 'channels/${channel.id}',
        before: {'leadUserId': channel.leadUserId},
        after: {'leadUserId': leadUserId},
      );
    } catch (e) {
      emit(ChannelFeedError((s) => s.channelLeadFailed('$e')));
    }
  }

  /// Removes a channel together with its branches and every report filed in
  /// them, so nothing is left pointing at a channel that is gone.
  Future<bool> deleteChannel({
    required ChannelModel channel,
    required List<ChannelModel> all,
    required String actorId,
    required String actorName,
    required bool isLeader,
  }) async {
    if (!isLeader) {
      emit(ChannelFeedError((s) => s.channelDeleteNotAllowed));
      return false;
    }
    try {
      // Parent links and paths both count, so a branch left behind by an
      // earlier delete goes with the channel instead of becoming a ghost.
      final doomed = channelsUnder(all, channel.id);
      final batch = _firestore.batch();
      for (final id in doomed) {
        // Everything filed under the channel goes with it: reports, the tasks
        // that were worked in it, and the alerts those tasks raised. Nothing
        // is left pointing at a channel that no longer exists.
        final reports = await _firestore
            .collection('reports')
            .where('channelPath', arrayContains: id)
            .get();
        for (final doc in reports.docs) {
          batch.delete(doc.reference);
        }
        final tasks = await _firestore
            .collection('tasks')
            .where('channelPath', arrayContains: id)
            .get();
        for (final doc in tasks.docs) {
          final alerts = await _firestore
              .collection('alerts')
              .where('taskId', isEqualTo: doc.id)
              .get();
          for (final alert in alerts.docs) {
            batch.delete(alert.reference);
          }
          batch.delete(doc.reference);
        }
        batch.delete(_firestore.collection('channels').doc(id));
      }
      await batch.commit();
      await _auditService.logChange(
        actorId: actorId,
        actorName: actorName,
        action: 'deleteChannel',
        target: 'channels/${channel.id}',
        before: channel.toMap(),
        after: const {},
      );
      return true;
    } catch (e) {
      emit(ChannelFeedError((s) => s.channelDeleteFailed('$e')));
      return false;
    }
  }

  /// Deletes one report. The alerts around it belong to the task, not to the
  /// report, so they stay where they are.
  Future<void> deleteReport({
    required String reportId,
    required String actorId,
    required String actorName,
    required bool isLeader,
  }) async {
    if (!isLeader) {
      emit(ChannelFeedError((s) => s.reportDeleteNotAllowed));
      return;
    }
    try {
      final batch = _firestore.batch();
      batch.delete(_firestore.collection('reports').doc(reportId));
      await batch.commit();
      await _auditService.logChange(
        actorId: actorId,
        actorName: actorName,
        action: 'deleteReport',
        target: 'reports/$reportId',
        before: const {},
        after: const {},
      );
    } catch (e) {
      emit(ChannelFeedError((s) => s.reportDeleteFailed('$e')));
    }
  }

  @override
  Future<void> close() async {
    await _channelsSub?.cancel();
    await _entriesSub?.cancel();
    return super.close();
  }
}
