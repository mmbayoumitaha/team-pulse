import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/models/link_model.dart';

/// The team's links, newest first, grouped by the heading each one carries.
class LinksCubit extends Cubit<List<LinkModel>> {
  LinksCubit({FirebaseFirestore? firestore})
    : _firestoreOverride = firestore,
      super(const []);

  final FirebaseFirestore? _firestoreOverride;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;

  FirebaseFirestore get _firestore =>
      _firestoreOverride ?? FirebaseFirestore.instance;

  /// Watches the links of one channel: any link whose path runs through it,
  /// so a link filed in a branch still belongs to the channel above it.
  void watch(String rootChannelId) {
    _sub?.cancel();
    _sub = _firestore
        .collection('links')
        .where('channelPath', arrayContains: rootChannelId)
        .snapshots()
        .listen(
      (snap) {
        final links = snap.docs
            .map((d) => LinkModel.fromMap(d.id, d.data()))
            .toList()
          ..sort((a, b) {
            final byGroup = a.group.toLowerCase().compareTo(
              b.group.toLowerCase(),
            );
            return byGroup != 0 ? byGroup : a.name.compareTo(b.name);
          });
        emit(links);
      },
      onError: (_) {},
    );
  }

  Future<void> add(LinkModel link) async {
    await _firestore.collection('links').add({
      ...link.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> remove(String id) async {
    await _firestore.collection('links').doc(id).delete();
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
