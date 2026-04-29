class AppConstants {
  // Firestore collections
  static const String usersCollection = 'users';
  static const String matchesCollection = 'matches';
  static const String chatsCollection = 'chats';
  static const String messagesCollection = 'messages';
  static const String sessionsCollection = 'sessions';
  static const String activitiesCollection = 'activities';
  static const String endorsementsCollection = 'endorsements';
  static const String skillsCollection = 'skills';
  static const String reportsCollection = 'reports';

  // Change this code to whatever you want — only someone with the code can register as admin
  static const String adminSecretCode = 'SKILLSWAP@ADMIN2024';

  // Agora – replace with your App ID from console.agora.io
  static const String agoraAppId = 'YOUR_AGORA_APP_ID';

  // Skill categories
  static const List<String> skillCategories = [
    'Coding',
    'Language',
    'Design',
    'Music',
    'Marketing',
    'Mathematics',
    'Science',
    'Writing',
    'Photography',
    'Cooking',
    'Sports',
    'Finance',
  ];

  static const List<String> popularSkills = [
    'Flutter',
    'Python',
    'JavaScript',
    'React',
    'Graphic Design',
    'UI/UX Design',
    'English',
    'Urdu',
    'Guitar',
    'Piano',
    'Digital Marketing',
    'SEO',
    'Data Science',
    'Machine Learning',
    'Photography',
    'Video Editing',
    'Accounting',
    'Statistics',
    'Physics',
    'Mathematics',
  ];

  static const List<String> proficiencyLevels = [
    'Beginner',
    'Intermediate',
    'Expert',
  ];

  static const List<String> pakistaniCities = [
    'Karachi',
    'Lahore',
    'Islamabad',
    'Rawalpindi',
    'Faisalabad',
    'Multan',
    'Peshawar',
    'Quetta',
    'Sialkot',
    'Gujranwala',
    'Hyderabad',
    'Abbottabad',
  ];

  // Session time slots
  static const List<String> timeSlots = [
    '09:00 AM',
    '10:00 AM',
    '11:30 AM',
    '01:00 PM',
    '02:30 PM',
    '04:00 PM',
    '05:30 PM',
    '07:00 PM',
    '08:30 PM',
  ];

  // Badge thresholds
  static const Map<String, int> badgeThresholds = {
    'First Session': 1,
    'Rising Learner': 5,
    'Skill Exchanger': 10,
    'Community Pillar': 25,
    'Master Swapper': 50,
  };
}
