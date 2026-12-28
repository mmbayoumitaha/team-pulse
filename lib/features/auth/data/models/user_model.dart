import '../../../../core/config/app_config_model.dart';

enum UserRole { leader, subLead, member }

enum SubTeam { software, hardware, mechanical }

class UserModel {
  /// The document id, which is the member's derived login email.
  final String id;
  final String name;
  final UserRole role;
  final SubTeam subTeam;
  final String? fcmToken;
  final int streakDays;
  final double rejectRate;

  /// True until the member sets their own PIN. The app keeps them on the
  /// change-PIN screen while it is set; only the Worker can clear it.
  final bool mustChangePin;
  final UserNotificationPrefs notificationPrefs;

  const UserModel({
    required this.id,
    required this.name,
    required this.role,
    required this.subTeam,
    this.fcmToken,
    this.streakDays = 0,
    this.rejectRate = 0.0,
    this.mustChangePin = false,
    this.notificationPrefs = const UserNotificationPrefs(),
  });

  bool get isLeader => role == UserRole.leader;
  bool get isSubLead => role == UserRole.subLead;
  bool get canManageTasks =>
      role == UserRole.leader || role == UserRole.subLead;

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
    fcmToken: map['fcmToken'],
    streakDays: map['streakDays'] ?? 0,
    rejectRate: (map['rejectRate'] as num?)?.toDouble() ?? 0.0,
    mustChangePin: map['mustChangePin'] ?? false,
    notificationPrefs: UserNotificationPrefs.fromMap(
      Map<String, dynamic>.from(map['notificationPrefs'] ?? const {}),
    ),
  );

  Map<String, dynamic> toMap() => {
    'name': name,
    'role': role.name,
    'subTeam': subTeam.name,
    'fcmToken': fcmToken,
    'streakDays': streakDays,
    'rejectRate': rejectRate,
    'mustChangePin': mustChangePin,
    'notificationPrefs': notificationPrefs.toMap(),
  };
}
