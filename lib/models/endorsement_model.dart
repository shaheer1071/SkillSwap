class EndorsementModel {
  final String endorsementId;
  final String skill;
  final String endorserUid;
  final String endorserName;
  final String? endorserPhoto;
  final String endorseeUid;
  final String sessionId;
  final DateTime createdAt;

  const EndorsementModel({
    required this.endorsementId,
    required this.skill,
    required this.endorserUid,
    required this.endorserName,
    this.endorserPhoto,
    required this.endorseeUid,
    required this.sessionId,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'endorsementId': endorsementId,
        'skill': skill,
        'endorserUid': endorserUid,
        'endorserName': endorserName,
        'endorserPhoto': endorserPhoto,
        'endorseeUid': endorseeUid,
        'sessionId': sessionId,
        'createdAt': createdAt.toIso8601String(),
      };

  factory EndorsementModel.fromMap(Map<String, dynamic> m) => EndorsementModel(
        endorsementId: m['endorsementId'] ?? '',
        skill: m['skill'] ?? '',
        endorserUid: m['endorserUid'] ?? '',
        endorserName: m['endorserName'] ?? '',
        endorserPhoto: m['endorserPhoto'],
        endorseeUid: m['endorseeUid'] ?? '',
        sessionId: m['sessionId'] ?? '',
        createdAt: m['createdAt'] != null
            ? DateTime.parse(m['createdAt'])
            : DateTime.now(),
      );
}
