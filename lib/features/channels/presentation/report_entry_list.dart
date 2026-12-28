import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/strings.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_ui.dart';
import '../../auth/data/models/user_model.dart';
import '../../reports/data/models/report_model.dart';
import 'report_entry_card.dart';

class ReportEntryList extends StatelessWidget {
  const ReportEntryList({
    super.key,
    required this.entries,
    required this.user,
    required this.leads,
  });

  final List<Map<String, dynamic>> entries;
  final UserModel user;
  final Map<String, String?> leads;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    if (entries.isEmpty) {
      return EmptyState(
        icon: Icons.notes_outlined,
        title: s.nothingHereTitle,
        message: s.nothingHereMessage,
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(Space.lg),
      itemCount: entries.length,
      separatorBuilder: (_, _) => const SizedBox(height: Space.sm),
      itemBuilder: (context, index) => ReportEntryCard(
        report: ReportModel.fromMap(
          (entries[index]['id'] ?? '') as String,
          entries[index],
        ),
        user: user,
        leads: leads,
      ),
    );
  }
}
