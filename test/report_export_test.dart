import 'package:flutter_test/flutter_test.dart';
import 'package:team_pulse/features/reports/data/models/report_model.dart';
import 'package:team_pulse/features/reports/export/report_export.dart';

ReportModel _report({
  String name = 'Sara',
  ReportStatus status = ReportStatus.approved,
  String done = 'Poured the slab',
  String learned = 'Curing takes longer in the cold',
  String? blockers = 'No pump; borrowed one',
  List<String> tags = const ['site'],
  String? reject,
  DateTime? at,
}) => ReportModel(
  id: 'r-${name.hashCode}',
  taskId: 't-1',
  userId: 'u-1',
  userName: name,
  channelPath: const ['Site', 'Concrete'],
  wordCount: (done.split(' ').length + learned.split(' ').length),
  whatDone: done,
  whatLearned: learned,
  blockersSolutions: blockers,
  status: status,
  submittedAt: at ?? DateTime.utc(2026, 12, 27, 9, 30),
  tags: tags,
  rejectReason: reject,
);

void main() {
  group('CSV', () {
    test('starts with the header a spreadsheet expects', () {
      final csv = ReportExport.csv([_report()]);
      expect(csv.split('\r\n').first, startsWith('submittedAt,member,task'));
      expect(csv.split('\r\n').first, endsWith('reviewedAt'));
    });

    test('quotes cells holding a comma, a quote or a newline', () {
      final csv = ReportExport.csv([
        _report(done: 'Cut, drilled and "finished"\nthe frame'),
      ]);
      expect(csv, contains('"Cut, drilled and ""finished""\nthe frame"'));
    });

    test('one row per report plus the header', () {
      final csv = ReportExport.csv([
        _report(name: 'Sara'),
        _report(name: 'Omar'),
      ]);
      expect(csv.split('\r\n'), hasLength(3));
    });

    test('carries the status and the rejection reason', () {
      final csv = ReportExport.csv([
        _report(status: ReportStatus.rejected, reject: 'Missing proof'),
      ]);
      expect(csv, contains(',rejected,'));
      expect(csv, contains('Missing proof'));
    });
  });

  group('Markdown', () {
    test('opens with the title and a summary of counts and words', () {
      final md = ReportExport.markdown([
        _report(name: 'Sara'),
        _report(name: 'Omar', status: ReportStatus.pendingReview),
      ], title: 'TeamPulse reports');
      expect(md, startsWith('# TeamPulse reports\n'));
      expect(md, contains('2 reports from 2 members'));
      expect(md, contains('1 approved'));
      expect(md, contains('1 pending'));
    });

    test('groups reports by member, each with its own heading', () {
      final md = ReportExport.markdown([
        _report(name: 'Sara', done: 'First'),
        _report(name: 'Sara', done: 'Second'),
        _report(name: 'Omar', done: 'Third'),
      ], title: 'Reports');
      expect(md.indexOf('## Omar'), lessThan(md.indexOf('## Sara')));
      expect(RegExp('^## Sara', multiLine: true).allMatches(md), hasLength(1));
      expect(md, contains('2 reports'));
    });

    test('a rejected report shows why', () {
      final md = ReportExport.markdown([
        _report(status: ReportStatus.rejected, reject: 'No proof attached'),
      ], title: 'Reports');
      expect(md, contains('**Rejected because.** No proof attached'));
    });

    test('no reports still produces a readable document', () {
      final md = ReportExport.markdown([], title: 'Reports');
      expect(md, contains('# Reports'));
      expect(md, contains('0 reports from 0 members'));
    });
  });

  test('a single report reads in the singular', () {
    final md = ReportExport.markdown([_report()], title: 'Reports');
    expect(md, contains('1 report from 1 member, 9 words.'));
    expect(md, contains('1 report, 9 words.'));
    expect(md, isNot(contains('1 reports')));
  });

  group('file name slug', () {
    test('reads like the channel, not like an id', () {
      expect(
        ReportExport.fileSlug(['Operations', 'Maintenance']),
        'operations-maintenance',
      );
    });

    test('drops punctuation and keeps it a legal file name', () {
      expect(ReportExport.fileSlug(['QA Two']), 'qa-two');
      expect(ReportExport.fileSlug(['Site / Civil']), 'site-civil');
    });

    test('never starts or ends with a dash', () {
      expect(ReportExport.fileSlug(['-Ops-']), 'ops');
    });
  });

  test('build picks the format asked for', () {
    final reports = [_report()];
    expect(
      ReportExport.build(reports, format: ExportFormat.csv, title: 'T'),
      startsWith('submittedAt'),
    );
    expect(
      ReportExport.build(reports, format: ExportFormat.markdown, title: 'T'),
      startsWith('# T'),
    );
  });
}
