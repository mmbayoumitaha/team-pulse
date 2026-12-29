import 'package:cloud_firestore/cloud_firestore.dart';

/// One link the team keeps: a name, what it is for, where it points, and the
/// group it belongs to.
///
/// Links used to exist only inside a task's report as a bare URL. A link with
/// a name and a description is something a person can find again; a group is
/// how a team keeps them apart - the design file, the video, the sheet.
class LinkModel {
  final String id;
  final String name;
  final String description;
  final String url;

  /// The group a link sits in, as the team names it. Free text on purpose: a
  /// group is a heading people agree on, not a record to administer.
  final String group;

  /// The channel the link belongs to, ids from the root down - the same path a
  /// task or a report carries, so a channel's links are found the same way.
  final List<String> channelPath;
  final String createdBy;
  final DateTime? createdAt;

  const LinkModel({
    required this.id,
    required this.name,
    this.description = '',
    required this.url,
    this.group = '',
    this.channelPath = const [],
    this.createdBy = '',
    this.createdAt,
  });

  factory LinkModel.fromMap(String id, Map<String, dynamic> map) => LinkModel(
    id: id,
    name: (map['name'] ?? '').toString(),
    description: (map['description'] ?? '').toString(),
    url: (map['url'] ?? '').toString(),
    group: (map['group'] ?? '').toString(),
    channelPath: List<String>.from(map['channelPath'] ?? const []),
    createdBy: (map['createdBy'] ?? '').toString(),
    createdAt: switch (map['createdAt']) {
      Timestamp t => t.toDate(),
      String s => DateTime.tryParse(s),
      _ => null,
    },
  );

  Map<String, dynamic> toMap() => {
    'name': name,
    'description': description,
    'url': url,
    'group': group,
    'channelPath': channelPath,
    'createdBy': createdBy,
  };
}
