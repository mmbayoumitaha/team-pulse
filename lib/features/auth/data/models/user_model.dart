enum UserRole { leader, subLead, member }

enum SubTeam { software, hardware, mechanical }

class UserModel {
  final String id;
  final String name;
  final String pinHash;
  final UserRole role;
  final SubTeam subTeam;
  final String? fcmToken;
  final int streakDays;
  final double rejectRate;

  const UserModel({
    required this.id,
    required this.name,
    required this.pinHash,
    required this.role,
    required this.subTeam,
    this.fcmToken,
    this.streakDays = 0,
    this.rejectRate = 0.0,
  });

  bool get isLeader => role == UserRole.leader;
  bool get isSubLead => role == UserRole.subLead;
  bool get canManageTasks =>
      role == UserRole.leader || role == UserRole.subLead;

  factory UserModel.fromMap(String id, Map<String, dynamic> map) => UserModel(
    id: id,
    name: map['name'] ?? '',
    pinHash: map['pinHash'] ?? '',
    role: UserRole.values.firstWhere(
      (e) => e.name == map['role'],
      orElse: () => UserRole.member,
    ),
    subTeam: SubTeam.values.firstWhere(
      (e) => e.name == map['subTeam'],
      orElse: () => SubTeam.software,
    ),
    fcmToken: map['fcmToken'],
    streakDays: map['streakDays'] ?? 0,
    rejectRate: (map['rejectRate'] as num?)?.toDouble() ?? 0.0,
  );

  Map<String, dynamic> toMap() => {
    'name': name,
    'pinHash': pinHash,
    'role': role.name,
    'subTeam': subTeam.name,
    'fcmToken': fcmToken,
    'streakDays': streakDays,
    'rejectRate': rejectRate,
  };
}
