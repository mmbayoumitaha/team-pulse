class ChannelModel {
  final String id;
  final String name;
  final String? parentId;

  /// Ids from the root channel down to this one, this channel last.
  final List<String> path;
  final String subTeam;
  final String? leadUserId;

  const ChannelModel({
    required this.id,
    required this.name,
    this.parentId,
    required this.path,
    required this.subTeam,
    this.leadUserId,
  });

  factory ChannelModel.fromMap(String id, Map<String, dynamic> map) =>
      ChannelModel(
        id: id,
        name: map['name'] ?? '',
        parentId: map['parentId'],
        path: List<String>.from(map['path'] ?? [id]),
        subTeam: map['subTeam'] ?? 'hardware',
        leadUserId: map['leadUserId'],
      );

  Map<String, dynamic> toMap() => {
    'name': name,
    'parentId': parentId,
    'path': path,
    'subTeam': subTeam,
    'leadUserId': leadUserId,
  };
}
