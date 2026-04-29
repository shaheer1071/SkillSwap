class SkillEntry {
  final String skill;
  final String proficiency; // beginner / intermediate / expert

  const SkillEntry({required this.skill, required this.proficiency});

  Map<String, dynamic> toMap() => {'skill': skill, 'proficiency': proficiency};

  factory SkillEntry.fromMap(Map<String, dynamic> m) =>
      SkillEntry(skill: m['skill'] ?? '', proficiency: m['proficiency'] ?? 'beginner');
}

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String bio;
  final String city;
  final String? photoUrl;
  final String? fcmToken;
  final List<SkillEntry> canTeach;
  final List<String> wantToLearn;
  final double rating;
  final int sessionsCount;
  final int totalHours;
  final Map<String, int> endorsements; // skill -> endorsement count
  final DateTime createdAt;
  final String role;       // "user" or "admin"
  final bool isBlocked;

  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.bio,
    required this.city,
    this.photoUrl,
    this.fcmToken,
    required this.canTeach,
    required this.wantToLearn,
    required this.rating,
    required this.sessionsCount,
    required this.totalHours,
    this.endorsements = const {},
    required this.createdAt,
    this.role = 'user',
    this.isBlocked = false,
  });

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'name': name,
        'email': email,
        'bio': bio,
        'city': city,
        'photoUrl': photoUrl,
        'fcmToken': fcmToken,
        'canTeach': canTeach.map((s) => s.toMap()).toList(),
        'wantToLearn': wantToLearn,
        'rating': rating,
        'sessionsCount': sessionsCount,
        'totalHours': totalHours,
        'endorsements': endorsements,
        'createdAt': createdAt.toIso8601String(),
        'role': role,
        'isBlocked': isBlocked,
      };

  factory UserModel.fromMap(Map<String, dynamic> m) => UserModel(
        uid: m['uid'] ?? '',
        name: m['name'] ?? '',
        email: m['email'] ?? '',
        bio: m['bio'] ?? '',
        city: m['city'] ?? '',
        photoUrl: m['photoUrl'],
        fcmToken: m['fcmToken'],
        canTeach: (m['canTeach'] as List<dynamic>? ?? [])
            .map((e) => SkillEntry.fromMap(Map<String, dynamic>.from(e as Map)))
            .toList(),
        wantToLearn: List<String>.from(m['wantToLearn'] ?? []),
        rating: (m['rating'] ?? 0.0).toDouble(),
        sessionsCount: m['sessionsCount'] ?? 0,
        totalHours: m['totalHours'] ?? 0,
        endorsements: m['endorsements'] != null
            ? Map<String, int>.from(
                (m['endorsements'] as Map).map(
                  (k, v) => MapEntry(k.toString(), (v as num).toInt()),
                ),
              )
            : const <String, int>{},
        createdAt: m['createdAt'] != null
            ? DateTime.parse(m['createdAt'])
            : DateTime.now(),
        // Support both old isAdmin:true and new role:"admin" fields
        role: m['role'] ?? (m['isAdmin'] == true ? 'admin' : 'user'),
        isBlocked: m['isBlocked'] ?? false,
      );

  UserModel copyWith({
    String? name,
    String? bio,
    String? city,
    String? photoUrl,
    String? fcmToken,
    List<SkillEntry>? canTeach,
    List<String>? wantToLearn,
    double? rating,
    int? sessionsCount,
    int? totalHours,
    Map<String, int>? endorsements,
    String? role,
    bool? isBlocked,
  }) =>
      UserModel(
        uid: uid,
        name: name ?? this.name,
        email: email,
        bio: bio ?? this.bio,
        city: city ?? this.city,
        photoUrl: photoUrl ?? this.photoUrl,
        fcmToken: fcmToken ?? this.fcmToken,
        canTeach: canTeach ?? this.canTeach,
        wantToLearn: wantToLearn ?? this.wantToLearn,
        rating: rating ?? this.rating,
        sessionsCount: sessionsCount ?? this.sessionsCount,
        totalHours: totalHours ?? this.totalHours,
        endorsements: endorsements ?? this.endorsements,
        createdAt: createdAt,
        role: role ?? this.role,
        isBlocked: isBlocked ?? this.isBlocked,
      );

  List<String> get teachableSkillNames => canTeach.map((s) => s.skill).toList();

  int endorsementCount(String skill) => endorsements[skill] ?? 0;

  int get totalEndorsements =>
      endorsements.values.fold(0, (sum, c) => sum + c);
}
