import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/policies/policy_engine.dart';
import '../../../core/services/audit_service.dart';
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
  final String message;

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
    _channelsSub = _firestore.collection('channels').snapshots().listen((snap) {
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
    }, onError: (e) => emit(ChannelFeedError('Channels sync error: $e')));
  }

  void watchChannelTree(String rootChannelId, {bool voicesOnly = false}) {
    _voicesOnly = voicesOnly;
    _entriesSub?.cancel();

    _entriesSub = _firestore
        .collection('reports')
        .where('channelPath', arrayContains: rootChannelId)
        .snapshots()
        .listen((snap) {
          _entries = snap.docs
              .map((d) => {'id': d.id, ...d.data()})
              .where((e) => !_voicesOnly || e['entryType'] == 'voice')
              .toList();
          emit(
            ChannelFeedLoaded(
              channels: _channels,
              entries: _entries,
              voicesOnly: _voicesOnly,
            ),
          );
        }, onError: (e) => emit(ChannelFeedError('Reports sync error: $e')));
  }

  Future<void> createChannel({
    required ChannelModel channel,
    required String actorId,
    required String actorName,
    required bool isLeader,
    required bool isSubLead,
  }) async {
    if (!PolicyEngine.canCreateChannel(
      isLeader: isLeader,
      isSubLead: isSubLead,
    )) {
      emit(ChannelFeedError('Only leader/sub-lead can create channels.'));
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
      emit(ChannelFeedError('Failed to create channel: $e'));
    }
  }

  @override
  Future<void> close() async {
    await _channelsSub?.cancel();
    await _entriesSub?.cancel();
    return super.close();
  }
}
