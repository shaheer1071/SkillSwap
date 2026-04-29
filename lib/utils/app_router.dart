import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../screens/splash_screen.dart';
import '../screens/onboarding_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/auth/admin_login_screen.dart';
import '../screens/main_shell.dart';
import '../screens/home/home_screen.dart';
import '../screens/matches/discovery_screen.dart';
import '../screens/chat/chat_list_screen.dart';
import '../screens/chat/chat_screen.dart';
import '../screens/sessions/sessions_screen.dart';
import '../screens/sessions/schedule_session_screen.dart';
import '../screens/sessions/rate_session_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/profile/edit_profile_screen.dart';
import '../screens/progress/progress_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/activity/activity_feed_screen.dart';
import '../screens/calls/call_screen.dart';
import '../screens/admin/admin_dashboard_screen.dart';
import '../screens/admin/admin_users_screen.dart';
import '../screens/admin/admin_skill_moderation_screen.dart';
import '../screens/admin/admin_reports_screen.dart';
import '../screens/admin/admin_sessions_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

GoRouter createRouter(BuildContext context) {
  final authProvider = Provider.of<AuthStateProvider>(context, listen: false);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    redirect: (context, state) {
      final isLoggedIn = authProvider.isAuthenticated;
      final isAuthRoute = state.matchedLocation == '/login' ||
          state.matchedLocation == '/register' ||
          state.matchedLocation == '/onboarding' ||
          state.matchedLocation == '/splash' ||
          state.matchedLocation == '/admin-login';

      if (!isLoggedIn && !isAuthRoute) return '/login';
      if (isLoggedIn &&
          (state.matchedLocation == '/login' ||
              state.matchedLocation == '/register')) {
        return '/home';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingScreen()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
      GoRoute(path: '/admin-login', builder: (_, __) => const AdminLoginScreen()),

      // Main shell with bottom navigation
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
          GoRoute(path: '/discovery', builder: (_, __) => const DiscoveryScreen()),
          GoRoute(path: '/chats', builder: (_, __) => const ChatListScreen()),
          GoRoute(path: '/sessions', builder: (_, __) => const SessionsScreen()),
          GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
        ],
      ),

      // Full-screen routes outside shell
      GoRoute(
        path: '/chat/:chatId',
        builder: (_, state) =>
            ChatScreen(chatId: state.pathParameters['chatId']!),
      ),
      GoRoute(
        path: '/schedule/:userId',
        builder: (_, state) =>
            ScheduleSessionScreen(partnerId: state.pathParameters['userId']!),
      ),
      GoRoute(
        path: '/rate/:sessionId',
        builder: (_, state) =>
            RateSessionScreen(sessionId: state.pathParameters['sessionId']!),
      ),
      GoRoute(path: '/edit-profile', builder: (_, __) => const EditProfileScreen()),
      GoRoute(path: '/progress', builder: (_, __) => const ProgressScreen()),
      GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
      GoRoute(path: '/activity', builder: (_, __) => const ActivityFeedScreen()),
      GoRoute(
        path: '/call/:partnerId',
        builder: (_, state) => CallScreen(
          channelId: state.pathParameters['partnerId']!,
          partnerName: state.uri.queryParameters['name'] ?? 'Partner',
          partnerPhoto: state.uri.queryParameters['photo'],
        ),
      ),

      // Admin routes (role check is enforced inside each screen)
      GoRoute(path: '/admin', builder: (_, __) => const AdminDashboardScreen()),
      GoRoute(path: '/admin/users', builder: (_, __) => const AdminUsersScreen()),
      GoRoute(path: '/admin/skills', builder: (_, __) => const AdminSkillModerationScreen()),
      GoRoute(path: '/admin/reports', builder: (_, __) => const AdminReportsScreen()),
      GoRoute(path: '/admin/sessions', builder: (_, __) => const AdminSessionsScreen()),
    ],
  );
}
