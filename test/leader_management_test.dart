import 'package:flutter_test/flutter_test.dart';
import 'package:team_pulse/core/i18n/strings.dart';
import 'package:team_pulse/features/auth/data/models/user_model.dart';
import 'package:team_pulse/features/members/cubit/members_cubit.dart';

UserModel _member(String id, String name, UserRole role) =>
    UserModel(id: id, name: name, role: role, subTeam: SubTeam.hardware);

void main() {
  group('the last leader stays', () {
    test('the only leader cannot be removed', () async {
      final cubit = MembersCubit();
      cubit.emit([_member('a@x.app', 'Ahmed', UserRole.leader)]);
      await expectLater(cubit.removeMember('a@x.app'), throwsStateError);
      await cubit.close();
    });

    test('the only leader cannot be demoted', () async {
      final cubit = MembersCubit();
      cubit.emit([_member('a@x.app', 'Ahmed', UserRole.leader)]);
      await expectLater(
        cubit.setRole('a@x.app', UserRole.member),
        throwsStateError,
      );
      await cubit.close();
    });

    test('a leader among several can be removed', () async {
      final cubit = MembersCubit();
      cubit.emit([
        _member('a@x.app', 'Ahmed', UserRole.leader),
        _member('m@x.app', 'Mona', UserRole.leader),
      ]);
      expect(cubit.isLastLeader('a@x.app'), isFalse);
      expect(cubit.leaderCount, 2);
      await cubit.close();
    });

    test('a member is never the last leader', () async {
      final cubit = MembersCubit();
      cubit.emit([_member('m@x.app', 'Mona', UserRole.member)]);
      expect(cubit.isLastLeader('m@x.app'), isFalse);
      await cubit.close();
    });
  });

  group('confirmations name what goes', () {
    test('deleting a channel counts its branches and reports', () {
      const s = StringsEn();
      final message = s.deleteChannelMessage('Connectors', 2, 5);
      expect(message, contains('2 branches'));
      expect(message, contains('5 reports'));
      expect(message, contains('everyone'));
    });

    test('an empty channel says only that it goes', () {
      const s = StringsEn();
      expect(s.deleteChannelMessage('Connectors', 0, 0), isNot(contains('0')));
    });

    test('deleting a task names it and its reports', () {
      const s = StringsEn();
      expect(s.deleteTaskTitle('Order pins'), contains('Order pins'));
      expect(s.deleteTaskMessage('Order pins', 1), contains('1 report'));
    });

    test('removing a member names them and keeps their reports', () {
      const s = StringsEn();
      expect(s.removeMemberTitle('Mona Saeed'), contains('Mona Saeed'));
      expect(s.removeMemberMessage('Mona Saeed'), contains('stay'));
    });

    test('the Arabic wording does the same', () {
      const s = StringsAr();
      expect(s.deleteChannelTitle('الموصلات'), contains('الموصلات'));
      expect(s.deleteTaskMessage('اطلب الموصلات', 3), contains('3'));
      expect(s.lastLeaderBlocked.isNotEmpty, isTrue);
    });
  });
}
