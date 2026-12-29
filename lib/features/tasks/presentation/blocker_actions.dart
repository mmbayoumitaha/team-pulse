import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_config_model.dart';
import '../../../core/services/notification_outcome.dart';
import '../../../core/services/notify_client.dart';
import '../../../core/theme/tokens.dart';
import '../../auth/data/models/user_model.dart';
import '../cubit/task_cubit.dart';
import '../data/models/task_model.dart';
import 'blocker_dialog.dart';

/// Raises or clears a blocker, from wherever the button happens to be.
///
/// The list card and the task page used to have their own copy of this, and
/// only one of them told the team. There is one path now: the write, then the
/// notification, and a notification that fails is recorded rather than
/// swallowed.
Future<void> setBlockerFrom(
  BuildContext context, {
  required TaskModel task,
  required UserModel user,
  required bool blocked,
}) async {
  final cubit = context.read<TaskCubit>();
  if (!blocked) {
    await cubit.setBlocker(
      task: task,
      hasBlocker: false,
      audience: BlockerAudience.channelTreeAndLeader,
    );
    return;
  }
  final result = await showDialog<(BlockerAudience, String)>(
    context: context,
    // A real scrim, so the card behind reads as behind and not as part of the
    // dialog - the default dim was too soft in the dark theme.
    barrierColor: Colors.black.withValues(alpha: Scrim.scrim),
    builder: (_) => const BlockerDialog(),
  );
  if (result == null) return;
  final saved = await cubit.setBlocker(
    task: task,
    hasBlocker: true,
    audience: result.$1,
    note: result.$2,
    raisedBy: user.id,
  );
  // Only tell the team about a blocker that actually landed in Firestore.
  if (!saved) return;
  await notifyOrRecord(kind: NotifyClient.blockerRaised, task: task);
}
