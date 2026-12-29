import 'package:cloud_firestore/cloud_firestore.dart';

import '../../features/tasks/data/models/task_model.dart';
import 'notify_client.dart';

/// Sends one event notification and records the failure when it does not go
/// out.
///
/// A notification that fails silently is the same as no notification: last
/// night a blocker was raised, nothing arrived, and working out why took an
/// hour. The send stays fire and forget for the screen - it never blocks the
/// write that triggered it - but a failure becomes an alert a person can read.
Future<bool> notifyOrRecord({
  required String kind,
  required TaskModel task,
  FirebaseFirestore? firestore,
}) async {
  final sent = await defaultNotifyClient().notify(
    kind: kind,
    targetId: task.id,
  );
  if (sent) return true;
  try {
    await (firestore ?? FirebaseFirestore.instance).collection('alerts').add({
      'type': 'notificationFailed',
      'taskId': task.id,
      'channelPath': task.channelPath,
      'message': 'A $kind notification for "${task.title}" could not be sent.',
      'createdAt': FieldValue.serverTimestamp(),
    });
  } catch (_) {
    // Nothing left to do: the failure is already the finding, and throwing
    // here would fail the action that succeeded.
  }
  return false;
}
