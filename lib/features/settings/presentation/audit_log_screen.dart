import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/strings.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_ui.dart';
import '../../../core/ui/bidi_text.dart';
import '../../../core/utils/dates.dart';

/// Who changed what, newest first.
///
/// Every audited write already lands in audit_logs; until now nothing read it
/// back. The screen is the leader's, and the rules say the same: reading the
/// log is a leader's permission, not a member's.
class AuditLogScreen extends StatelessWidget {
  const AuditLogScreen({super.key, this.firestore});

  /// Injected in tests; the app uses the default instance.
  final FirebaseFirestore? firestore;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final db = firestore ?? FirebaseFirestore.instance;
    return Scaffold(
      body: Column(
        children: [
          AppTopBar(
            title: s.auditLog,
            subtitle: s.auditLogHint,
            showBack: true,
          ),
          Expanded(
            child: ContentWidth(
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: db
                    .collection('audit_logs')
                    .orderBy('createdAt', descending: true)
                    .limit(200)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return ErrorState(
                      message: s.auditLogEmpty,
                      onRetry: () => Navigator.of(context).maybePop(),
                    );
                  }
                  if (!snapshot.hasData) {
                    return const SkeletonList(rows: 4);
                  }
                  final docs = snapshot.data!.docs;
                  if (docs.isEmpty) {
                    return EmptyState(
                      icon: Icons.history,
                      title: s.auditLog,
                      message: s.auditLogEmpty,
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      Space.lg,
                      Space.lg,
                      Space.lg,
                      Space.xxl,
                    ),
                    itemCount: docs.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: Space.sm),
                    itemBuilder: (context, index) {
                      final data = docs[index].data();
                      final at = (data['createdAt'] as Timestamp?)?.toDate();
                      return _AuditRow(
                        actor: (data['actorName'] ?? '').toString(),
                        action: (data['action'] ?? '').toString(),
                        target: (data['target'] ?? '').toString(),
                        at: at,
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AuditRow extends StatelessWidget {
  const _AuditRow({
    required this.actor,
    required this.action,
    required this.target,
    required this.at,
  });

  final String actor;
  final String action;
  final String target;
  final DateTime? at;

  @override
  Widget build(BuildContext context) {
    final when = at == null
        ? ''
        : '${formatDate(at!)} '
              '${at!.hour.toString().padLeft(2, '0')}:'
              '${at!.minute.toString().padLeft(2, '0')}';
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(actor, style: TypeScale.title)),
              Text(
                when,
                style: TypeScale.label.copyWith(
                  color: context.colors.textFaint,
                ),
              ),
            ],
          ),
          const SizedBox(height: Space.xs),
          BidiText(
            '$action · $target',
            style: TypeScale.bodySmall.copyWith(
              color: context.colors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
