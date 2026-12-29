class ChannelModel {
  final String id;
  final String name;
  final String? parentId;

  /// Ids from the root channel down to this one, this channel last.
  final List<String> path;
  final String? leadUserId;

  const ChannelModel({
    required this.id,
    required this.name,
    this.parentId,
    required this.path,
    this.leadUserId,
  });

  factory ChannelModel.fromMap(String id, Map<String, dynamic> map) =>
      ChannelModel(
        id: id,
        name: map['name'] ?? '',
        parentId: map['parentId'],
        path: List<String>.from(map['path'] ?? [id]),
        leadUserId: map['leadUserId'],
      );

  Map<String, dynamic> toMap() => {
    'name': name,
    'parentId': parentId,
    'path': path,
    'leadUserId': leadUserId,
  };
}
