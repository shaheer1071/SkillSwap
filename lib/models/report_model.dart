class ReportModel {
  final String id;
  final String reporterId;
  final String reporterName;
  final String reportedId;   // uid of reported user (or skill/chat id)
  final String reportedName;
  final String type;   // user / skill / chat
  final String reason;
  final String status; // pending / resolved / dismissed
  final DateTime createdAt;

  const ReportModel({
    required this.id,
    required this.reporterId,
    required this.reporterName,
    required this.reportedId,
    required this.reportedName,
    required this.type,
    required this.reason,
    required this.status,
    required this.createdAt,
  });

  factory ReportModel.fromMap(Map<String, dynamic> m, String id) => ReportModel(
        id: id,
        reporterId: m['reporterId'] ?? '',
        reporterName: m['reporterName'] ?? 'Unknown',
        reportedId: m['reportedId'] ?? '',
        reportedName: m['reportedName'] ?? 'Unknown',
        type: m['type'] ?? 'user',
        reason: m['reason'] ?? '',
        status: m['status'] ?? 'pending',
        createdAt: m['createdAt'] != null
            ? DateTime.parse(m['createdAt'])
            : DateTime.now(),
      );

  Map<String, dynamic> toMap() => {
        'reporterId': reporterId,
        'reporterName': reporterName,
        'reportedId': reportedId,
        'reportedName': reportedName,
        'type': type,
        'reason': reason,
        'status': status,
        'createdAt': createdAt.toIso8601String(),
      };
}
