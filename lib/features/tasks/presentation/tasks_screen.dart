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

  List<ChannelModel> _channels(BuildContext context) {
    final state = context.read<ChannelFeedCubit>().state;
    return state is ChannelFeedLoaded ? state.channels : const [];
  }

  Future<void> _openCreate(BuildContext context) async {
    final channels = _channels(context);
    final created = await showDialog<TaskModel>(
      context: context,
      builder: (_) => CreateTaskDialog(user: user, channels: channels),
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
