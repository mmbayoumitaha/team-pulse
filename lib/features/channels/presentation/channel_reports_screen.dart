import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/strings.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_ui.dart';
import '../../auth/data/models/user_model.dart';
import '../../reports/cubit/report_cubit.dart';
import '../cubit/channel_feed_cubit.dart';
import '../data/models/channel_model.dart';
import 'report_entry_list.dart';

class ChannelReportsScreen extends StatelessWidget {
  const ChannelReportsScreen({
    super.key,
    required this.channel,
    required this.user,
    this.feedCubit,
    this.reportCubit,
  });

  final ChannelModel channel;
  final UserModel user;

  /// Supplied by previews and tests; the app builds its own.
  final ChannelFeedCubit? feedCubit;
  final ReportCubit? reportCubit;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final feed = feedCubit;
    final reports = reportCubit;
    return MultiBlocProvider(
      providers: [
        if (feed != null)
          BlocProvider<ChannelFeedCubit>.value(value: feed)
        else
          BlocProvider(
            create: (_) => ChannelFeedCubit()
              ..watchChannels()
              ..watchChannelTree(channel.id),
          ),
        if (reports != null)
          BlocProvider<ReportCubit>.value(value: reports)
        else
          BlocProvider(create: (_) => ReportCubit()),
      ],
      child: DefaultTabController(
        length: 3,
        child: Scaffold(
          body: Column(
            children: [
              AppTopBar(
                title: channel.name,
                subtitle: s.subTeam(channel.subTeam),
                showBack: true,
                bottom: TabBar(
                  indicatorColor: AppColors.accent,
                  indicatorSize: TabBarIndicatorSize.label,
                  dividerColor: AppColors.border,
                  labelColor: AppColors.text,
                  unselectedLabelColor: AppColors.textFaint,
                  labelStyle: TypeScale.label,
                  unselectedLabelStyle: TypeScale.label,
                  tabs: [
                    Tab(text: s.tabAll),
                    Tab(text: s.tabVoice),
                    Tab(text: s.tabKnowledge),
                  ],
                ),
              ),
              Expanded(
                child: BlocBuilder<ChannelFeedCubit, ChannelFeedState>(
                  builder: (context, state) {
                    if (state is ChannelFeedError) {
                      return ErrorState(message: state.message);
                    }
                    if (state is! ChannelFeedLoaded) {
                      return const SkeletonList(rows: 3);
                    }
                    final leads = <String, String?>{
                      for (final c in state.channels) c.id: c.leadUserId,
                    };
                    final all = state.entries;
                    final voice = all
                        .where((e) => e['entryType'] == 'voice')
                        .toList();
                    final knowledge = all
                        .where(
                          (e) =>
                              e['entryType'] == 'report' ||
                              e['entryType'] == 'message',
                        )
                        .toList();
                    return TabBarView(
                      children: [
                        ReportEntryList(entries: all, user: user, leads: leads),
                        ReportEntryList(
                          entries: voice,
                          user: user,
                          leads: leads,
                        ),
                        ReportEntryList(
                          entries: knowledge,
                          user: user,
                          leads: leads,
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
