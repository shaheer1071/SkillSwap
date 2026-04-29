class SkillModel {
  final String id;
  final String title;
  final String description;
  final String category;
  final String userId;
  final String userName;
  final String status; // pending / approved / rejected
  final DateTime createdAt;

  const SkillModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.userId,
    required this.userName,
    required this.status,
    required this.createdAt,
  });

  factory SkillModel.fromMap(Map<String, dynamic> m, String id) => SkillModel(
        id: id,
        title: m['title'] ?? '',
        description: m['description'] ?? '',
        category: m['category'] ?? '',
        userId: m['userId'] ?? '',
        userName: m['userName'] ?? 'Unknown',
        status: m['status'] ?? 'pending',
        createdAt: m['createdAt'] != null
            ? DateTime.parse(m['createdAt'])
            : DateTime.now(),
      );

  Map<String, dynamic> toMap() => {
        'title': title,
        'description': description,
        'category': category,
        'userId': userId,
        'userName': userName,
        'status': status,
        'createdAt': createdAt.toIso8601String(),
      };
}
