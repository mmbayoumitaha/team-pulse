import '../data/models/report_model.dart';

/// The two shapes a member can take their reports away in.
enum ExportFormat { csv, markdown }

/// What the export covers: one member's own reports, or everything they can
/// see. A leader exports the whole team; a member their own.
enum ExportScope { mine, team }

/// Turns reports into text. Pure functions, so the file that leaves the app is
/// exactly what the tests here describe - no widget, no platform, no clock.
class ReportExport {
  const ReportExport._();

  static String build(
    List<ReportModel> reports, {
    required ExportFormat format,
    required String title,
  }) => switch (format) {
    ExportFormat.csv => csv(reports),
    ExportFormat.markdown => markdown(reports, title: title),
  };

  /// One row per report, RFC 4180 quoting, a header a spreadsheet understands.
  static String csv(List<ReportModel> reports) {
    const header = [
      'submittedAt',
      'member',
      'task',
      'status',
      'channel',
      'wordCount',
      'whatDone',
      'whatLearned',
      'blockersSolutions',
      'proofUrl',
      'voiceUrl',
      'voiceDurationSec',
      'tags',
      'rejectReason',
      'reviewedBy',
      'reviewedAt',
    ];
    final rows = <List<String>>[header];
    for (final report in reports) {
      rows.add([
        report.submittedAt.toIso8601String(),
        report.userName,
        report.taskId,
        report.status.name,
        report.channelPath.join('/'),
        '${report.wordCount}',
        report.whatDone,
        report.whatLearned,
        report.blockersSolutions ?? '',
        report.proofUrl ?? '',
        report.voiceUrl ?? '',
        report.voiceDurationSec?.toString() ?? '',
        report.tags.join(' '),
        report.rejectReason ?? '',
        report.reviewedBy ?? '',
        report.reviewedAt?.toIso8601String() ?? '',
      ]);
    }
    return rows.map((row) => row.map(_cell).join(',')).join('\r\n');
  }

  /// A readable document: a summary, then the reports grouped by member.
  static String markdown(List<ReportModel> reports, {required String title}) {
    final buffer = StringBuffer()
      ..writeln('# $title')
      ..writeln()
      ..writeln(_summary(reports));
    final byMember = <String, List<ReportModel>>{};
    for (final report in reports) {
      byMember.putIfAbsent(report.userName, () => []).add(report);
    }
    final names = byMember.keys.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    for (final name in names) {
      final own = byMember[name]!
        ..sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
      buffer
        ..writeln()
        ..writeln('## $name')
        ..writeln()
        ..writeln(
          '${_count(own.length, 'report')}, ${_count(_words(own), 'word')}.',
        );
      for (final report in own) {
        buffer
          ..writeln()
          ..writeln('### ${_date(report.submittedAt)} - ${report.status.name}')
          ..writeln()
          ..writeln('**What they did.** ${report.whatDone}')
          ..writeln()
          ..writeln('**What they learned.** ${report.whatLearned}');
        if ((report.blockersSolutions ?? '').isNotEmpty) {
          buffer
            ..writeln()
            ..writeln(
              '**Blockers and solutions.** ${report.blockersSolutions}',
            );
        }
        if (report.tags.isNotEmpty) {
          buffer
            ..writeln()
            ..writeln('**Tags.** ${report.tags.join(', ')}');
        }
        if ((report.rejectReason ?? '').isNotEmpty) {
          buffer
            ..writeln()
            ..writeln('**Rejected because.** ${report.rejectReason}');
        }
        if ((report.voiceUrl ?? '').isNotEmpty) {
          buffer
            ..writeln()
            ..writeln(
              '**Voice note.** ${report.voiceUrl} '
              '(${report.voiceDurationSec ?? 0}s)',
            );
        }
        if ((report.proofUrl ?? '').isNotEmpty) {
          buffer
            ..writeln()
            ..writeln('**Proof.** ${report.proofUrl}');
        }
      }
    }
    return buffer.toString();
  }

  /// A file-name-safe slug from human labels: lower case, words joined by a
  /// dash, nothing that a file system argues with.
  static String fileSlug(List<String> parts) => parts
      .map(
        (part) => part
            .toLowerCase()
            .replaceAll(RegExp('[^a-z0-9]+'), '-')
            .replaceAll(RegExp(r'^-+|-+$'), ''),
      )
      .where((part) => part.isNotEmpty)
      .join('-');

  static String _summary(List<ReportModel> reports) {
    final counts = <String, int>{};
    for (final report in reports) {
      counts[report.status.name] = (counts[report.status.name] ?? 0) + 1;
    }
    final parts = counts.entries.map((e) => '${e.value} ${e.key}').toList()
      ..sort();
    final members = reports.map((r) => r.userName).toSet().length;
    return [
      '${_count(reports.length, 'report')} from '
          '${_count(members, 'member')}, ${_count(_words(reports), 'word')}.',
      if (parts.isNotEmpty) parts.join(', '),
    ].join(' ');
  }

  /// '1 report', '2 reports' - the counts are read by a person, not a machine.
  static String _count(int value, String noun) =>
      '$value $noun${value == 1 ? '' : 's'}';

  static int _words(List<ReportModel> reports) =>
      reports.fold(0, (sum, report) => sum + report.wordCount);

  static String _date(DateTime time) =>
      '${time.year.toString().padLeft(4, '0')}-'
      '${time.month.toString().padLeft(2, '0')}-'
      '${time.day.toString().padLeft(2, '0')}';

  /// A cell is quoted when it holds a comma, a quote or a line break, and an
  /// inner quote doubles, which is what a spreadsheet expects.
  static String _cell(String value) {
    final needsQuotes =
        value.contains(',') || value.contains('"') || value.contains('\n');
    final escaped = value.replaceAll('"', '""');
    return needsQuotes ? '"$escaped"' : escaped;
  }
}
