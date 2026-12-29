import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/strings.dart';
import '../../../core/services/worker_api.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_ui.dart';
import '../../../core/ui/confirm_dialog.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../../auth/data/models/user_model.dart';
import '../../channels/data/models/channel_model.dart';
import '../../tasks/cubit/task_cubit.dart';
import '../../tasks/data/models/task_model.dart';
import '../cubit/members_cubit.dart';
import 'temp_pin_dialog.dart';

/// One person in full: their role, the channels they lead and the work still
/// open on them, with the leader's actions on them.
///
/// The row in the members list used to carry three icon buttons, which read as
/// a toolbar rather than a roster, and the role menu opened away from the row
/// it belonged to. Here every control sits on the line it changes.
class PersonScreen extends StatelessWidget {
  const PersonScreen({
    super.key,
    required this.member,
    required this.viewer,
    required this.channels,
    this.taskCubit,
  });

  final UserModel member;

  /// The person looking at the page; their own page offers no role change.
  final UserModel viewer;

  final List<ChannelModel> channels;

  /// Supplied by previews and tests; the app builds its own.
  final TaskCubit? taskCubit;

  List<ChannelModel> get _led =>
      [for (final c in channels) if (c.leadUserId == member.id) c];

  Future<void> _setRole(BuildContext context, UserRole role) async {
    final s = context.strings;
    final messenger = ScaffoldMessenger.of(context);
    final cubit = context.read<MembersCubit>();
    if (role != UserRole.leader && cubit.isLastLeader(member.id)) {
      messenger.showSnackBar(SnackBar(content: Text(s.lastLeaderBlocked)));
      return;
    }
    try {
      await cubit.setRole(member.id, role);
      messenger.showSnackBar(
        SnackBar(content: Text(s.roleChanged(member.name, s.role(role.name)))),
      );
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(s.roleChangeFailed)));
    }
  }

  Future<void> _resetPin(BuildContext context) async {
    final s = context.strings;
    final messenger = ScaffoldMessenger.of(context);
    final pin = await showDialog<String>(
      context: context,
      builder: (_) => const TempPinDialog(),
    );
    if (pin == null || pin.length < AuthCubit.minPinLength) return;
    final failure = await const WorkerApi().resetPin(email: member.id, pin: pin);
    final message = switch (failure) {
      '' => s.pinReset(member.name),
      'bad_pin' => s.pinNotDigits,
      'short_pin' => s.pinTooShort,
      'not_a_leader' => s.onlyLeaderManages,
      'unreachable' => s.workerUnreachable,
      _ => s.workerFailed,
    };
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _remove(BuildContext context) async {
    final s = context.strings;
    final cubit = context.read<MembersCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final confirmed = await showConfirm(
      context: context,
      title: s.removeMemberTitle(member.name),
      message: s.removeMemberMessage(member.name),
      confirmLabel: s.removeMemberConfirm,
    );
    if (!confirmed) return;
    if (cubit.isLastLeader(member.id)) {
      messenger.showSnackBar(SnackBar(content: Text(s.lastLeaderBlocked)));
      return;
    }
    final failure = await const WorkerApi().removeMember(email: member.id);
    if (failure.isEmpty) {
      try {
        await cubit.releaseWork(member.id);
      } catch (_) {
        // The removal itself succeeded; the roster refresh shows the rest.
      }
    }
    final message = switch (failure) {
      '' => s.memberRemoved(member.name),
      'last_leader' => s.lastLeaderOnServer,
      'not_a_leader' => s.onlyLeaderManages,
      'unreachable' => s.workerUnreachable,
      _ => s.workerFailed,
    };
    messenger.showSnackBar(SnackBar(content: Text(message)));
    if (failure.isEmpty) navigator.maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final led = _led;
    return Scaffold(
      body: Column(
        children: [
          AppTopBar(
            title: member.name,
            subtitle: led.isEmpty
                ? s.role(member.role.name)
                : '${s.role(member.role.name)} · ${led.map((c) => c.name).join(', ')}',
            showBack: true,
          ),
          Expanded(
            child: ContentWidth(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  Space.lg,
                  Space.lg,
                  Space.lg,
                  Space.xl,
                ),
                children: [
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SectionHeader(title: s.roleLabel),
                        const SizedBox(height: Space.xs),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                s.role(member.role.name),
                                style: TypeScale.body,
                              ),
                            ),
                            if (member.id != viewer.id)
                              PopupMenuButton<UserRole>(
                                tooltip: s.changeRole,
                                onSelected: (role) => _setRole(context, role),
                                itemBuilder: (_) => [
                                  for (final role in UserRole.values)
                                    PopupMenuItem(
                                      value: role,
                                      enabled: role != member.role,
                                      child: Text(s.role(role.name)),
                                    ),
                                ],
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      s.changeRole,
                                      style: TypeScale.label.copyWith(
                                        color: context.colors.accent,
                                      ),
                                    ),
                                    const SizedBox(width: Space.xs),
                                    Icon(
                                      Icons.expand_more,
                                      size: 18,
                                      color: context.colors.accent,
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Space.lg),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SectionHeader(title: s.channelsLed),
                        const SizedBox(height: Space.xs),
                        if (led.isEmpty)
                          Text(
                            s.noChannelsLed,
                            style: TypeScale.bodySmall.copyWith(
                              color: context.colors.textMuted,
                            ),
                          )
                        else
                          for (final channel in led)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: Space.xxs,
                              ),
                              child: Text(channel.name, style: TypeScale.body),
                            ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Space.lg),
                  _OpenWork(member: member, cubit: taskCubit),
                  if (member.id != viewer.id) ...[
                    const SizedBox(height: Space.lg),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SectionHeader(title: s.personActions),
                          const SizedBox(height: Space.sm),
                          Wrap(
                            spacing: Space.sm,
                            runSpacing: Space.sm,
                            children: [
                              AppButtons.tonal(
                                context,
                                s.resetPin,
                                () => _resetPin(context),
                              ),
                              AppButtons.danger(
                                context,
                                s.removeMember,
                                () => _remove(context),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The tasks still open on this person, read straight from the tasks stream so
/// the page is right even when the tasks screen has never been opened.
class _OpenWork extends StatelessWidget {
  const _OpenWork({required this.member, this.cubit});

  final UserModel member;

  /// Supplied by previews and tests; the page builds its own otherwise.
  final TaskCubit? cubit;

  @override
  Widget build(BuildContext context) {
    final given = cubit;
    if (given != null) {
      return BlocProvider<TaskCubit>.value(
        value: given,
        child: _OpenWorkCard(member: member),
      );
    }
    return BlocProvider(
      create: (_) {
        final created = TaskCubit();
        try {
          created.watchTasks();
        } catch (_) {
          // A preview or a test has no Firestore behind it; the card then says
          // there is nothing open instead of throwing on the way in.
        }
        return created;
      },
      child: _OpenWorkCard(member: member),
    );
  }
}

class _OpenWorkCard extends StatelessWidget {
  const _OpenWorkCard({required this.member});

  final UserModel member;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return BlocBuilder<TaskCubit, TaskState>(
      builder: (context, state) {
        final tasks = switch (state) {
          TaskLoaded(:final tasks) => [
            for (final t in tasks)
              if (t.assignedTo == member.id && t.status != TaskStatus.approved) t,
          ],
          _ => const <TaskModel>[],
        };
        return AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(title: s.openWork),
              const SizedBox(height: Space.xs),
              if (tasks.isEmpty)
                Text(
                  s.nothingOpen,
                  style: TypeScale.bodySmall.copyWith(
                    color: context.colors.textMuted,
                  ),
                )
              else
                for (final task in tasks)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: Space.xxs),
                    child: Text(task.title, style: TypeScale.body),
                  ),
            ],
          ),
        );
      },
    );
  }
}
