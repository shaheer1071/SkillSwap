# SkillSwap — Peer-to-Peer Skill Exchange Platform

> **Learn. Teach. Grow.** — A Flutter mobile app where Pakistani students exchange skills for free. No payments, just knowledge.

---

## Table of Contents

- [About the Project](#about-the-project)
- [Features](#features)
- [Tech Stack](#tech-stack)
- [Architecture](#architecture)
- [Project Structure](#project-structure)
- [Firebase Setup](#firebase-setup)
- [Getting Started](#getting-started)
- [Screenshots](#screenshots)
- [How the Matching Algorithm Works](#how-the-matching-algorithm-works)

---

## About the Project

SkillSwap is a **peer-to-peer skill exchange mobile application** built with Flutter and Firebase, designed for Pakistani students. Instead of paying for courses, users teach what they know and learn what they need — completely free.

**Example:**  
Ali knows Flutter and wants to learn Guitar.  
Sara knows Guitar and wants to learn Flutter.  
→ SkillSwap matches them as **perfect bidirectional partners**.

---

## Features

| Feature | Description |
|---------|-------------|
| **Authentication** | Email/password login, Google Sign-In, password reset |
| **Smart Matching** | Bidirectional algorithm — matches users who can teach each other |
| **Real-time Chat** | Instant messaging with Firebase Realtime Database |
| **Video Calling** | Live video sessions powered by Agora RTC |
| **Session Scheduling** | Book, manage, and cancel learning sessions |
| **Ratings & Reviews** | Rate partners after sessions; average rating auto-calculated |
| **Skill Endorsements** | Endorse a partner's skill after a completed session |
| **Activity Feed** | Notification inbox for matches, sessions, and endorsements |
| **Progress Tracker** | Charts, badges, and stats (sessions, hours, rating) |
| **Admin Dashboard** | Block/unblock users, moderate skills, resolve reports |
| **Dark Mode** | Full dark/light theme toggle, persisted across sessions |
| **Onboarding** | 3-slide animated introduction for first-time users |

---

## Tech Stack

| Category | Technology |
|----------|-----------|
| **Framework** | Flutter (Dart) |
| **State Management** | Provider (ChangeNotifier) |
| **Navigation** | GoRouter |
| **Authentication** | Firebase Auth + Google Sign-In |
| **Database** | Cloud Firestore (user data, sessions, matches) |
| **Real-time DB** | Firebase Realtime Database (chat messages) |
| **File Storage** | Firebase Storage (profile photos) |
| **Push Notifications** | Firebase Cloud Messaging (FCM) |
| **Video Calling** | Agora RTC Engine |
| **Charts** | fl_chart |
| **Image Loading** | cached_network_image |
| **Local Storage** | SharedPreferences |

---

## Architecture

This project follows the **Provider Pattern** with a clean 3-layer architecture:

```
┌─────────────────────────────────────┐
│          UI Layer (Screens)         │  ← Displays data, calls provider methods
├─────────────────────────────────────┤
│    State Layer (Providers)          │  ← Holds state, calls services
├─────────────────────────────────────┤
│    Service Layer (Services)         │  ← Communicates with Firebase
├─────────────────────────────────────┤
│         Firebase Backend            │  ← Firestore, Auth, Storage, RTDB
└─────────────────────────────────────┘
```

**Why Provider?**
- Single source of truth — data lives in providers, not scattered in widgets
- `notifyListeners()` triggers reactive UI rebuilds only where needed
- Easy to test services and providers independently
- Official Flutter recommendation for medium-large apps

---

## Project Structure

```
lib/
├── main.dart                    # App entry point, Firebase init, MultiProvider setup
├── app.dart                     # Root MaterialApp.router with theme & routing
├── firebase_options.dart        # Auto-generated Firebase config
│
├── models/                      # Pure data classes (toMap / fromMap)
│   ├── user_model.dart          # User profile with skills, ratings, endorsements
│   ├── skill_model.dart         # Skill proposals for admin moderation
│   ├── match_model.dart         # A match between two users with score
│   ├── chat_model.dart          # Chat room metadata
│   ├── message_model.dart       # Single chat message (text or session_request)
│   ├── session_model.dart       # Scheduled session with ratings
│   ├── activity_model.dart      # Notification/activity entry
│   ├── endorsement_model.dart   # Skill endorsement record
│   └── report_model.dart        # User/content report
│
├── services/                    # Firebase communication layer
│   ├── auth_service.dart        # FirebaseAuth — login, register, Google, sign-out
│   ├── firestore_service.dart   # All Firestore CRUD operations
│   ├── matching_service.dart    # Bidirectional skill matching algorithm
│   ├── chat_service.dart        # Realtime Database — messages & chat rooms
│   ├── session_service.dart     # Session scheduling & rating recalculation
│   ├── activity_service.dart    # Activity feed read/write/mark-read
│   ├── storage_service.dart     # Firebase Storage — profile photo upload
│   ├── endorsement_service.dart # Atomic endorsement writes
│   ├── notification_service.dart# FCM push + local notifications (Singleton)
│   ├── admin_service.dart       # Admin-only operations
│   └── call_service.dart        # Agora RTC video call management (Singleton)
│
├── providers/                   # ChangeNotifier state managers
│   ├── auth_provider.dart       # Auth state, login/logout methods
│   ├── user_provider.dart       # Current user profile + matches
│   ├── chat_provider.dart       # Chat list & message streams
│   ├── session_provider.dart    # Sessions list, schedule, rate
│   ├── theme_provider.dart      # Dark/light mode with SharedPreferences
│   └── activity_provider.dart  # Real-time activity feed + unread count
│
├── utils/
│   ├── app_router.dart          # GoRouter — all routes + auth redirect guard
│   ├── app_theme.dart           # Brand colors, gradients, light & dark ThemeData
│   └── constants.dart           # Firestore collection names, skill lists, admin code
│
├── widgets/                     # Reusable UI components
│   ├── skill_chip.dart          # Skill tag with proficiency color coding
│   ├── chat_bubble.dart         # Message bubble + session request card
│   ├── app_loading.dart         # Centered spinner with optional message
│   └── empty_state.dart         # Empty list illustration with action button
│
└── screens/
    ├── splash_screen.dart        # Animated launch screen with auth routing
    ├── onboarding_screen.dart    # 3-slide PageView intro
    ├── main_shell.dart           # Bottom navigation bar shell (ShellRoute)
    ├── auth/
    │   ├── login_screen.dart
    │   ├── register_screen.dart
    │   └── admin_login_screen.dart
    ├── home/home_screen.dart     # Dashboard — stats, categories, top matches
    ├── matches/discovery_screen.dart  # Full match list with connect actions
    ├── chat/
    │   ├── chat_list_screen.dart
    │   └── chat_screen.dart
    ├── sessions/
    │   ├── sessions_screen.dart
    │   ├── schedule_session_screen.dart
    │   └── rate_session_screen.dart
    ├── profile/
    │   ├── profile_screen.dart
    │   └── edit_profile_screen.dart
    ├── progress/progress_screen.dart
    ├── settings/settings_screen.dart
    ├── activity/activity_feed_screen.dart
    ├── calls/call_screen.dart
    └── admin/
        ├── admin_dashboard_screen.dart
        ├── admin_users_screen.dart
        ├── admin_skill_moderation_screen.dart
        ├── admin_reports_screen.dart
        └── admin_sessions_screen.dart
```

---

## Firebase Setup

This project uses the following Firebase services. You need to create your own Firebase project and replace the config files.

### 1. Create a Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project named **SkillSwap**

### 2. Enable Services

| Service | Path in Console |
|---------|----------------|
| Authentication | Build → Authentication → Sign-in method → Enable Email/Password and Google |
| Firestore Database | Build → Firestore Database → Create database (Production mode) |
| Realtime Database | Build → Realtime Database → Create database |
| Storage | Build → Storage → Get started |
| Cloud Messaging | Automatically enabled with the project |

### 3. Add Your App

- **Android:** Add Android app → download `google-services.json` → place in `android/app/`
- **iOS:** Add iOS app → download `GoogleService-Info.plist` → place in `ios/Runner/`

### 4. Run FlutterFire CLI

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

This regenerates `lib/firebase_options.dart` for your project.

### 5. Firestore Security Rules

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{uid} {
      allow read: if request.auth != null;
      allow write: if request.auth.uid == uid;

      match /matches/{matchId} {
        allow read, write: if request.auth.uid == uid;
      }
      match /activities/{activityId} {
        allow read, write: if request.auth.uid == uid;
      }
      match /endorsements/{endorsementId} {
        allow read: if request.auth != null;
        allow write: if request.auth != null;
      }
    }
    match /sessions/{sessionId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null;
    }
    match /skills/{skillId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null;
    }
    match /reports/{reportId} {
      allow read, write: if request.auth != null;
    }
  }
}
```

### 6. Realtime Database Rules

```json
{
  "rules": {
    "chats": {
      "$chatId": {
        ".read": "auth != null",
        ".write": "auth != null"
      }
    },
    "messages": {
      "$chatId": {
        ".read": "auth != null",
        ".write": "auth != null"
      }
    }
  }
}
```

### 7. Agora Video Calling

1. Create an account at [console.agora.io](https://console.agora.io/)
2. Create a new project and copy the **App ID**
3. Replace in `lib/utils/constants.dart`:

```dart
static const String agoraAppId = 'YOUR_AGORA_APP_ID';
```

### 8. Admin Account

To register as admin, use the admin login screen and enter the secret code:

```
SKILLSWAP@ADMIN2024
```

You can change this code in `lib/utils/constants.dart`:

```dart
static const String adminSecretCode = 'SKILLSWAP@ADMIN2024';
```

---

## Getting Started

### Prerequisites

- Flutter SDK `>=3.0.0`
- Dart SDK `>=3.0.0`
- Android Studio / VS Code with Flutter extension
- A configured Firebase project (see [Firebase Setup](#firebase-setup))

### Installation

```bash
# 1. Clone the repository
git clone https://github.com/shaheer1071/SkillSwap.git
cd SkillSwap

# 2. Install dependencies
flutter pub get

# 3. Run the app
flutter run
```

### Build for Release

```bash
# Android APK
flutter build apk --release

# Android App Bundle
flutter build appbundle --release

# iOS
flutter build ios --release
```

---

## How the Matching Algorithm Works

The matching algorithm is **bidirectional** — both directions must have at least one skill overlap for a match to qualify.

```
For each candidate user:

  theyCanTeachMe = (their teach skills) ∩ (my learn skills)
  iCanTeachThem  = (my teach skills) ∩ (their learn skills)

  ✓ Valid match → BOTH sets must be non-empty
  ✗ Invalid     → if either set is empty, skip

  match score = theyCanTeachMe.count + iCanTeachThem.count

→ Sort all valid matches by score (descending)
→ Save top 20 matches per user
```

**Example:**

| | Me | Sara |
|-|----|------|
| Can teach | Flutter, Python | Guitar, Piano |
| Wants to learn | Guitar, Spanish | Flutter |

- `theyCanTeachMe` = {Guitar} → size 1
- `iCanTeachThem` = {Flutter} → size 1
- Both non-empty ✓ → **score = 2** → Valid match!

The algorithm runs automatically every time a user saves or updates their profile.

---

## Firestore Data Model

```
users/{uid}
  ├── name, email, bio, city, photoUrl
  ├── canTeach: [{skill, proficiency}]
  ├── wantToLearn: [string]
  ├── rating, sessionsCount, totalHours
  ├── endorsements: {skill: count}
  ├── role: "user" | "admin"
  ├── isBlocked: bool
  ├── fcmToken: string
  │
  ├── matches/{matchedUid}
  │     └── score, status, matchedAt
  │
  ├── activities/{activityId}
  │     └── type, title, body, isRead, createdAt
  │
  └── endorsements/{endorsementId}
        └── skill, endorserUid, sessionId, createdAt

sessions/{sessionId}
  └── participants[], skill, scheduledAt, status, ratings[]

skills/{skillId}           ← Admin moderation queue
  └── title, category, userId, status (pending/approved/rejected)

reports/{reportId}         ← User reports
  └── reporterId, reportedId, reason, status
```

---

## Dependencies

```yaml
# Firebase
firebase_core, firebase_auth, cloud_firestore,
firebase_database, firebase_storage, firebase_messaging

# State & Navigation
provider, go_router

# Auth
google_sign_in

# UI
cached_network_image, image_picker, fl_chart

# Notifications
flutter_local_notifications

# Video Calling
agora_rtc_engine, permission_handler

# Utilities
intl, uuid, shared_preferences
```

---

## Built With

- [Flutter](https://flutter.dev/) — UI framework
- [Firebase](https://firebase.google.com/) — Backend & database
- [Agora](https://www.agora.io/) — Video calling SDK
- [Provider](https://pub.dev/packages/provider) — State management
- [GoRouter](https://pub.dev/packages/go_router) — Navigation

---

## Author

**Shaheer** — [@shaheer1071](https://github.com/shaheer1071)

---

*SkillSwap — Learn. Teach. Grow.*
