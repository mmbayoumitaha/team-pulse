import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/strings.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_ui.dart';
import '../../auth/data/models/user_model.dart';
import '../cubit/task_cubit.dart';
import '../data/models/task_model.dart';
import 'create_task_dialog.dart';
import 'task_card.dart';

class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key, required this.user, this.cubit});

  final UserModel user;

  /// Supplied by previews and tests; the app builds its own.
  final TaskCubit? cubit;

  @override
  Widget build(BuildContext context) {
    final provided = cubit;
    if (provided != null) {
      return BlocProvider<TaskCubit>.value(
        value: provided,
        child: TasksView(user: user),
      );
    }
    return BlocProvider(
      create: (_) => TaskCubit()..watchTasks(),
      child: TasksView(user: user),
    );
  }
}

class TasksView extends StatelessWidget {
  const TasksView({super.key, required this.user});

  final UserModel user;

  Future<void> _openCreate(BuildContext context) async {
    final created = await showDialog<TaskModel>(
      context: context,
      builder: (_) => CreateTaskDialog(user: user),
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
              message: state.message,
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
