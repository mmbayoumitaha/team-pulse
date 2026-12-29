import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/strings.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_ui.dart';
import '../../../core/ui/bidi_text.dart';
import '../../../core/ui/labeled_text.dart';
import '../../alerts/cubit/alerts_cubit.dart';
import '../../alerts/data/models/alert_model.dart';
import '../../auth/data/models/user_model.dart';
import '../../auth/presentation/change_pin_screen.dart';
import '../../reports/data/models/report_model.dart';
import '../cubit/my_reports_cubit.dart';
import '../../reports/export/report_export.dart';
import '../../reports/export/save_file.dart';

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

/// Writes the member's own reports out as CSV or Markdown and says where the
/// file went, in the words the platform needs: a path on a desktop, the file
/// name in the downloads on the web.
Future<void> _export(BuildContext context, ExportFormat format) async {
  final s = context.strings;
  final messenger = ScaffoldMessenger.of(context);
  final reports = context.read<MyReportsCubit>().state;
  if (reports.isEmpty) {
    messenger.showSnackBar(SnackBar(content: Text(s.exportEmpty)));
    return;
  }
  final now = DateTime.now();
  final stamp =
      '${now.year.toString().padLeft(4, '0')}-'
      '${now.month.toString().padLeft(2, '0')}-'
      '${now.day.toString().padLeft(2, '0')}';
  final extension = format == ExportFormat.csv ? 'csv' : 'md';
  try {
    final where = await saveExport(
      fileName: 'teampulse-reports-$stamp.$extension',
      contents: ReportExport.build(
        reports,
        format: format,
        title: 'TeamPulse reports',
      ),
    );
    messenger.showSnackBar(SnackBar(content: Text(s.exportSaved(where))));
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(s.workerFailed)));
  }
}

class ProfileView extends StatelessWidget {
  const ProfileView({super.key, required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return BlocProvider(
      create: (_) => AlertsCubit()..watch(user.id),
      child: BlocBuilder<MyReportsCubit, List<ReportModel>>(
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
                          width: Sizes.avatar,
                          height: Sizes.avatar,
                          decoration: BoxDecoration(
                            color: context.colors.accentSoft,
                            borderRadius: BorderRadius.circular(Radii.md),
                          ),
                          child: Center(
                            child: Text(
                              _initials(user.name),
                              style: TypeScale.title.copyWith(
                                color: context.colors.accent,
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
                              const SizedBox(height: Space.xxs),
                              Text(
                                // The role alone. The sub-team used to be
                                // printed here, which read as "Leader ·
                                // Software" with no Software channel in the
                                // team - the same claim the members card no
                                // longer makes.
                                s.role(user.role.name),
                                style: TypeScale.label.copyWith(
                                  color: context.colors.textFaint,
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
                          minHeight: Sizes.progress,
                          backgroundColor: context.colors.borderStrong,
                          valueColor: AlwaysStoppedAnimation(
                            context.colors.accent,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: Space.sm),
                    Text(
                      s.reportsApproved(approved, reports.length),
                      style: TypeScale.label.copyWith(
                        color: context.colors.textFaint,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Space.lg),
              AppCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: Space.lg,
                  vertical: Space.md,
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        ChangePinScreen(user: user, popOnSuccess: true),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.lock_outline,
                      size: Sizes.iconSm,
                      color: context.colors.textMuted,
                    ),
                    const SizedBox(width: Space.md),
                    Expanded(
                      child: Text(s.changePinAction, style: TypeScale.body),
                    ),
                    DirectionalChevron(),
                  ],
                ),
              ),
              const SizedBox(height: Space.lg),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(title: s.exportTitle),
                    Row(
                      children: [
                        AppButtons.tonal(
                          context,
                          s.exportCsv,
                          () => _export(context, ExportFormat.csv),
                        ),
                        const SizedBox(width: Space.sm),
                        AppButtons.tonal(
                          context,
                          s.exportMarkdown,
                          () => _export(context, ExportFormat.markdown),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Space.xl),
              SectionHeader(title: s.alerts),
              BlocBuilder<AlertsCubit, List<AlertModel>>(
                builder: (context, alerts) {
                  if (alerts.isEmpty) {
                    return AppCard(
                      child: Text(
                        s.noAlerts,
                        style: TypeScale.bodySmall.copyWith(
                          color: context.colors.textMuted,
                        ),
                      ),
                    );
                  }
                  return Column(
                    children: [
                      for (final alert in alerts.take(5)) ...[
                        AppCard(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.alertKind(alert.type),
                                style: TypeScale.label.copyWith(
                                  color: context.colors.accent,
                                ),
                              ),
                              const SizedBox(width: Space.sm),
                              Expanded(
                                child: BidiText(
                                  alert.message,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TypeScale.bodySmall,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: Space.sm),
                      ],
                    ],
                  );
                },
              ),
              const SizedBox(height: Space.xl),
              SectionHeader(title: s.history),
              if (reports.isEmpty)
                EmptyState(
                  icon: Icons.history,
                  title: s.noReportsTitle,
                  message: s.noReportsMessage,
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
                            child: BidiText(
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
                      LabeledText(
                        label: s.learnedLabel,
                        text: report.whatLearned,
                        maxLines: 2,
                        style: TypeScale.bodySmall.copyWith(
                          color: context.colors.textMuted,
                        ),
                      ),
                      if (report.rejectReason != null) ...[
                        const SizedBox(height: Space.sm),
                        LabeledText(
                          label: s.rejectedLabel,
                          text: report.rejectReason!,
                          style: TypeScale.label.copyWith(
                            color: context.colors.rejected,
                          ),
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
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }
}
