import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/strings.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_ui.dart';
import '../../auth/data/models/user_model.dart';
import '../../channels/cubit/channel_feed_cubit.dart';
import '../../channels/data/models/channel_model.dart';
import '../cubit/task_cubit.dart';
import '../data/models/task_model.dart';
import 'create_task_dialog.dart';
import 'task_card.dart';

class TasksScreen extends StatelessWidget {
  const TasksScreen({
    super.key,
    required this.user,
    this.cubit,
    this.feedCubit,
  });

  final UserModel user;

  /// Supplied by previews and tests; the app builds its own.
  final TaskCubit? cubit;
  final ChannelFeedCubit? feedCubit;

  @override
  Widget build(BuildContext context) {
    final provided = cubit;
    final feed = feedCubit;
    return MultiBlocProvider(
      providers: [
        if (provided != null)
          BlocProvider<TaskCubit>.value(value: provided)
        else
          BlocProvider(create: (_) => TaskCubit()..watchTasks()),
        // The new-task dialog files a task under a channel, so the screen
        // watches the channel list as well.
        if (feed != null)
          BlocProvider<ChannelFeedCubit>.value(value: feed)
        else
          BlocProvider(create: (_) => ChannelFeedCubit()..watchChannels()),
      ],
      child: TasksView(user: user),
    );
  }
}

class TasksView extends StatelessWidget {
  const TasksView({super.key, required this.user});

  final UserModel user;

  Future<void> _openCreate(BuildContext context) async {
    final feed = context.read<ChannelFeedCubit>();
    if (feed.state is! ChannelFeedLoaded) {
      // Give the channel query a moment before the sheet decides there are
      // none: opening it on the loading state is what filed tasks with no
      // channel and told the leader to go and create one.
      await feed.stream
          .firstWhere((state) => state is ChannelFeedLoaded)
          .timeout(const Duration(seconds: 4), onTimeout: () => feed.state);
    }
    if (!context.mounted) return;
    final created = await showDialog<TaskModel>(
      context: context,
      // The dialog route sits above this screen's providers, so the cubit is
      // handed over directly rather than looked up from the route's context.
      builder: (_) => BlocBuilder<ChannelFeedCubit, ChannelFeedState>(
        bloc: feed,
        builder: (context, state) => CreateTaskDialog(
          user: user,
          channels: state is ChannelFeedLoaded
              ? state.channels
              : const <ChannelModel>[],
        ),
      ),
    );
    if (created == null || !context.mounted) return;
    await context.read<TaskCubit>().createTask(
      created,
      canCreateCore: user.canManageTasks,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Scaffold(
      body: BlocBuilder<TaskCubit, TaskState>(
        builder: (context, state) {
          if (state is TaskLoading) {
            return const SkeletonList();
          }
          if (state is TaskError) {
            return ErrorState(
              message: state.message(context.strings),
              onRetry: () => context.read<TaskCubit>().watchTasks(),
            );
          }
          final tasks = (state as TaskLoaded).tasks;
          if (tasks.isEmpty) {
            return EmptyState(
              icon: Icons.checklist_outlined,
              title: s.noTasksTitle,
              message: s.noTasksMessage,
              action: AppButtons.tonal(
                context,
                s.createFirstTask,
                () => _openCreate(context),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(
              Space.lg,
              Space.lg,
              Space.lg,
              useGlassNav ? kFabClearance : Space.lg,
            ),
            itemCount: tasks.length,
            separatorBuilder: (_, _) => const SizedBox(height: Space.sm),
            itemBuilder: (context, index) =>
                TaskCard(task: tasks[index], user: user),
          );
        },
      ),
      floatingActionButton: Padding(
        padding: EdgeInsets.only(
          bottom: useGlassNav ? kNavClearance - Space.xs : 0,
        ),
        child: FloatingActionButton.extended(
          onPressed: () => _openCreate(context),
          icon: const Icon(Icons.add),
          label: Text(s.newTask),
        ),
      ),
    );
  }
}
