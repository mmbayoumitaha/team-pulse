import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_ui.dart';
import '../../auth/data/models/user_model.dart';
import '../../reports/data/models/report_model.dart';
import '../cubit/my_reports_cubit.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.user, this.cubit});

  final UserModel user;

  /// Supplied by previews and tests; the app builds its own.
  final MyReportsCubit? cubit;

  @override
  Widget build(BuildContext context) {
    final provided = cubit;
    if (provided != null) {
      return BlocProvider<MyReportsCubit>.value(
        value: provided,
        child: ProfileView(user: user),
      );
    }
    return BlocProvider(
      create: (_) => MyReportsCubit()..watch(user.id),
      child: ProfileView(user: user),
    );
  }
}

class ProfileView extends StatelessWidget {
  const ProfileView({super.key, required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MyReportsCubit, List<ReportModel>>(
      builder: (context, reports) {
        final approved = reports
            .where((r) => r.status == ReportStatus.approved)
            .length;
        final progress = reports.isEmpty ? 0.0 : approved / reports.length;
        return ListView(
          padding: const EdgeInsets.fromLTRB(
            Space.lg,
            Space.lg,
            Space.lg,
            kNavClearance,
          ),
          children: [
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.accentSoft,
                          borderRadius: BorderRadius.circular(Radii.md),
                        ),
                        child: Center(
                          child: Text(
                            _initials(user.name),
                            style: TypeScale.title.copyWith(
                              color: AppColors.accent,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: Space.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(user.name, style: TypeScale.title),
                            const SizedBox(height: 2),
                            Text(
                              '${user.role.name} · ${user.subTeam.name}',
                              style: TypeScale.label.copyWith(
                                color: AppColors.textFaint,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: Space.lg),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(Radii.pill),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: progress),
                      duration: Motion.normal,
                      curve: Motion.curve,
                      builder: (_, value, _) => LinearProgressIndicator(
                        value: value,
                        minHeight: 6,
                        backgroundColor: AppColors.border,
                        valueColor: AlwaysStoppedAnimation(AppColors.accent),
                      ),
                    ),
                  ),
                  const SizedBox(height: Space.sm),
                  Text(
                    '$approved of ${reports.length} reports approved',
                    style: TypeScale.label.copyWith(color: AppColors.textFaint),
                  ),
                ],
              ),
            ),
            const SizedBox(height: Space.xl),
            const SectionHeader(title: 'HISTORY'),
            if (reports.isEmpty)
              const EmptyState(
                icon: Icons.history,
                title: 'No reports yet',
                message:
                    'Reports you submit show up here with their review '
                    'status.',
              ),
            for (final report in reports) ...[
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            report.whatDone,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TypeScale.body,
                          ),
                        ),
                        const SizedBox(width: Space.sm),
                        StatusChip(status: report.status.name),
                      ],
                    ),
                    const SizedBox(height: Space.sm),
                    Text(
                      'Learned: ${report.whatLearned}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TypeScale.bodySmall.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                    if (report.rejectReason != null) ...[
                      const SizedBox(height: Space.sm),
                      Text(
                        'Rejected: ${report.rejectReason}',
                        style: TypeScale.label.copyWith(color: AppColors.clay),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: Space.sm),
            ],
          ],
        );
      },
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }
}
