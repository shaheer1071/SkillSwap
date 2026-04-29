class ActivityModel {
  final String activityId;
  final String type; // new_match | session_scheduled | skill_endorsed | session_rated | session_completed
  final String title;
  final String body;
  final String targetUid;
  final String? actorUid;
  final String? actorName;
  final String? actorPhoto;
  final Map<String, dynamic>? metadata;
  final bool isRead;
  final DateTime createdAt;

  const ActivityModel({
    required this.activityId,
    required this.type,
    required this.title,
    required this.body,
    required this.targetUid,
    this.actorUid,
    this.actorName,
    this.actorPhoto,
    this.metadata,
    this.isRead = false,
    required this.createdAt,
  });

  ActivityModel copyWith({bool? isRead}) => ActivityModel(
        activityId: activityId,
        type: type,
        title: title,
        body: body,
        targetUid: targetUid,
        actorUid: actorUid,
        actorName: actorName,
        actorPhoto: actorPhoto,
        metadata: metadata,
        isRead: isRead ?? this.isRead,
        createdAt: createdAt,
      );

  Map<String, dynamic> toMap() => {
        'activityId': activityId,
        'type': type,
        'title': title,
        'body': body,
        'targetUid': targetUid,
        'actorUid': actorUid,
        'actorName': actorName,
        'actorPhoto': actorPhoto,
        'metadata': metadata,
        'isRead': isRead,
        'createdAt': createdAt.toIso8601String(),
      };

  factory ActivityModel.fromMap(Map<String, dynamic> m) => ActivityModel(
        activityId: m['activityId'] ?? '',
        type: m['type'] ?? '',
        title: m['title'] ?? '',
        body: m['body'] ?? '',
        targetUid: m['targetUid'] ?? '',
        actorUid: m['actorUid'],
        actorName: m['actorName'],
        actorPhoto: m['actorPhoto'],
        metadata: m['metadata'] != null
            ? Map<String, dynamic>.from(m['metadata'])
            : null,
        isRead: m['isRead'] ?? false,
        createdAt: m['createdAt'] != null
            ? DateTime.parse(m['createdAt'])
            : DateTime.now(),
      );
}
