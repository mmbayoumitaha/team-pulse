import '../../../../core/config/app_config_model.dart';

/// The four tiers. A general leader is above a leader: only they hand out
/// permissions, and their scope is the whole team. A role is chosen when the
/// person is added and never changes afterwards.
enum UserRole { generalLeader, leader, subLead, member }

enum SubTeam { software, hardware, mechanical }

/// One permission a person can hold. The scope it applies in is separate,
/// because a sub-lead's task.edit is real inside their own channel and means
/// nothing outside it.
enum PermissionFlag {
  taskEdit('task.edit'),
  taskDelete('task.delete'),
  taskApprove('task.approve'),
  taskReassign('task.reassign'),
  channelManage('channel.manage'),
  memberManage('member.manage'),
  memberPermissions('member.permissions'),
  notifyAll('notify.all');

  const PermissionFlag(this.wire);

  /// The name the document and the rules use.
  final String wire;

  static PermissionFlag? fromWire(String value) {
    for (final flag in PermissionFlag.values) {
      if (flag.wire == value) return flag;
    }
    return null;
  }
}

/// Where a permission applies: nowhere, the channel they lead and its
/// branches, every channel of their sub-team, or the whole team.
enum PermissionScope { none, ownChannel, subTeam, team }

class UserModel {
  /// The document id, which is the member's derived login email.
  final String id;
  final String name;
  final UserRole role;
  final SubTeam subTeam;

  /// True until the member sets their own PIN. The app keeps them on the
  /// change-PIN screen while it is set; only the Worker can clear it.
  final bool mustChangePin;
  final UserNotificationPrefs notificationPrefs;

  /// Per-person overrides. A flag that is absent takes the role default, so a
  /// document written before permissions existed keeps working.
  final Map<PermissionFlag, PermissionScope> permissions;

  const UserModel({
    required this.id,
    required this.name,
    required this.role,
    required this.subTeam,
    this.mustChangePin = false,
    this.notificationPrefs = const UserNotificationPrefs(),
    this.permissions = const {},
  });

  bool get isGeneralLeader => role == UserRole.generalLeader;
  bool get isLeader =>
      role == UserRole.leader || role == UserRole.generalLeader;
  bool get isSubLead => role == UserRole.subLead;
  bool get canManageTasks =>
      isLeader || role == UserRole.subLead;

  factory UserModel.fromMap(String id, Map<String, dynamic> map) => UserModel(
    id: id,
    name: map['name'] ?? '',
    role: UserRole.values.firstWhere(
      (e) => e.name == map['role'],
      orElse: () => UserRole.member,
    ),
    subTeam: SubTeam.values.firstWhere(
      (e) => e.name == map['subTeam'],
      orElse: () => SubTeam.software,
    ),
    mustChangePin: map['mustChangePin'] ?? false,
    notificationPrefs: UserNotificationPrefs.fromMap(
      Map<String, dynamic>.from(map['notificationPrefs'] ?? const {}),
    ),
    permissions: _permissionsFromMap(map['permissions']),
  );

  static Map<PermissionFlag, PermissionScope> _permissionsFromMap(Object? raw) {
    if (raw is! Map) return const {};
    final out = <PermissionFlag, PermissionScope>{};
    for (final entry in raw.entries) {
      final flag = PermissionFlag.fromWire('${entry.key}');
      if (flag == null) continue;
      for (final scope in PermissionScope.values) {
        if (scope.name == '${entry.value}') out[flag] = scope;
      }
    }
    return out;
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'role': role.name,
    'subTeam': subTeam.name,
    'mustChangePin': mustChangePin,
    'notificationPrefs': notificationPrefs.toMap(),
  };
}
