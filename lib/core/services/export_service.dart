import '../../features/reports/data/models/report_model.dart';

class ExportService {
  static String toMarkdown(List<ReportModel> reports) {
    final buf = StringBuffer('# TeamPulse Reports\n\n');
    for (final r in reports) {
      buf.writeln(
        '## ${r.userName} (${r.status.name}) - '
        '${r.submittedAt.toIso8601String()}',
      );
      buf.writeln('- Channel Path: ${r.channelPath.join(" > ")}');
      buf.writeln('- Words: ${r.wordCount}');
      buf.writeln('- Done: ${r.whatDone}');
      buf.writeln('- Learned: ${r.whatLearned}');
      if (r.tags.isNotEmpty) {
        buf.writeln('- Tags: ${r.tags.join(", ")}');
      }
      if (r.blockersSolutions != null) {
        buf.writeln('- Blockers/Solutions: ${r.blockersSolutions}');
      }
      if (r.voiceUrl != null) {
        buf.writeln('- Voice (${r.voiceDurationSec ?? 0}s): ${r.voiceUrl}');
      }
      if (r.proofUrl != null) {
        buf.writeln('- Proof: ${r.proofUrl}');
      }
      if (r.rejectReason != null) {
        buf.writeln('- Reject Reason: ${r.rejectReason}');
      }
      buf.writeln();
    }
    return buf.toString();
  }

  static String toCsv(List<ReportModel> reports) {
    String esc(String? s) => '"${(s ?? '').replaceAll('"', '""')}"';
    final buf = StringBuffer(
      'User,TaskId,ChannelPath,Status,Words,WhatDone,WhatLearned,Tags,VoiceUrl,Proof,RejectReason\n',
    );
    for (final r in reports) {
      buf.writeln(
        [
          esc(r.userName),
          esc(r.taskId),
          esc(r.channelPath.join(' > ')),
          esc(r.status.name),
          r.wordCount,
          esc(r.whatDone),
          esc(r.whatLearned),
          esc(r.tags.join('|')),
          esc(r.voiceUrl),
          esc(r.proofUrl),
          esc(r.rejectReason),
        ].join(','),
      );
    }
    return buf.toString();
  }
}
