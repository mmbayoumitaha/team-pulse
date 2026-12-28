import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/config/app_config_model.dart';

/// Reads settings/app_config and keeps it current for the whole app.
class AppConfigCubit extends Cubit<AppConfigModel> {
  final FirebaseFirestore _firestore;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _sub;

  AppConfigCubit({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      super(const AppConfigModel());

  void watch() {
    _sub?.cancel();
    _sub = _firestore
        .collection('settings')
        .doc('app_config')
        .snapshots()
        .listen(
          (doc) => emit(
            doc.exists
                ? AppConfigModel.fromMap(doc.data()!)
                : const AppConfigModel(),
          ),
          onError: (_) {},
        );
  }

  Future<void> save(AppConfigModel config) async {
    await _firestore
        .collection('settings')
        .doc('app_config')
        .set(config.toMap(), SetOptions(merge: true));
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
