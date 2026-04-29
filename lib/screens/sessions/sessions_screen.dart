import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../providers/session_provider.dart';
import '../../models/session_model.dart';
import '../../utils/app_theme.dart';
import '../../widgets/app_loading.dart';
import '../../widgets/empty_state.dart';

class SessionsScreen extends StatefulWidget {
  const SessionsScreen({super.key});
  @override
  State<SessionsScreen> createState() => _SessionsScreenState();
}

class _SessionsScreenState extends State<SessionsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    final uid = context.read<AuthStateProvider>().user?.uid ?? '';
    context.read<SessionProvider>().loadSessions(uid);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sessions = context.watch<SessionProvider>();
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Sessions'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => context.go('/home'),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(18),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withAlpha(30)),
            ),
            child: TabBar(
              controller: _tabs,
              indicator: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(10),
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white.withAlpha(160),
              dividerColor: Colors.transparent,
              padding: const EdgeInsets.all(4),
              tabs: const [
                Tab(text: 'Upcoming'),
                Tab(text: 'Completed'),
              ],
            ),
          ),
        ),
      ),
      body: sessions.isLoading
          ? const AppLoading()
          : TabBarView(
              controller: _tabs,
              children: [
                _SessionList(sessions: sessions.upcoming, isUpcoming: true),
                _SessionList(sessions: sessions.completed, isUpcoming: false),
              ],
            ),
    );
  }
}

class _SessionList extends StatelessWidget {
  final List<SessionModel> sessions;
  final bool isUpcoming;
  const _SessionList({required this.sessions, required this.isUpcoming});

  @override
  Widget build(BuildContext context) {
    if (sessions.isEmpty) {
      return EmptyState(
        icon: Icons.calendar_month_outlined,
        title: isUpcoming ? 'No upcoming sessions' : 'No completed sessions',
        subtitle: isUpcoming
            ? 'Chat with a match and tap the calendar icon to schedule a session.'
            : 'Your completed sessions will appear here.',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 28),
      itemCount: sessions.length,
      itemBuilder: (_, i) {
        final session = sessions[i];
        if (!isUpcoming) {
          return _SessionCard(session: session, isUpcoming: false);
        }
        // Upcoming sessions: swipe left to cancel
        return Dismissible(
          key: Key(session.sessionId),
          direction: DismissDirection.endToStart,
          confirmDismiss: (_) => _confirmCancel(context),
          onDismissed: (_) async {
            final ok = await context
                .read<SessionProvider>()
                .cancelSession(session.sessionId);
            if (context.mounted && !ok) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Could not cancel session.')),
              );
            }
          },
          background: Container(
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: AppTheme.error,
              borderRadius: BorderRadius.circular(18),
            ),
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 24),
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.cancel_outlined, color: Colors.white, size: 24),
                SizedBox(height: 4),
                Text('Cancel',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          child: _SessionCard(session: session, isUpcoming: true),
        );
      },
    );
  }

  Future<bool?> _confirmCancel(BuildContext context) => showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Cancel Session',
              style: TextStyle(fontWeight: FontWeight.w700)),
          content: const Text(
              'Are you sure you want to cancel this session? This cannot be undone.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Keep it',
                  style: TextStyle(color: AppTheme.textSecondary)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.error,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Cancel Session'),
            ),
          ],
        ),
      );
}

class _SessionCard extends StatelessWidget {
  final SessionModel session;
  final bool isUpcoming;
  const _SessionCard({required this.session, required this.isUpcoming});

  @override
  Widget build(BuildContext context) {
    final myUid = context.read<AuthStateProvider>().user?.uid ?? '';
    final hasRated = session.ratings.any((r) => r.raterId == myUid);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 22),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCard : AppTheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
            color: isDark ? AppTheme.darkDivider : AppTheme.divider),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            // Colored left accent
            Container(
              width: 5,
              decoration: BoxDecoration(
                gradient: isUpcoming
                    ? AppTheme.primaryGradient
                    : const LinearGradient(
                        colors: [Color(0xFF94A3B8), Color(0xFF94A3B8)]),
                borderRadius:
                    const BorderRadius.horizontal(left: Radius.circular(18)),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Status + date row
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: isUpcoming
                                ? AppTheme.primary.withAlpha(12)
                                : AppTheme.success.withAlpha(12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: isUpcoming
                                      ? AppTheme.primary
                                      : AppTheme.success,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                isUpcoming ? 'Upcoming' : 'Completed',
                                style: TextStyle(
                                  color: isUpcoming
                                      ? AppTheme.primary
                                      : AppTheme.success,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        Text(
                          DateFormat('MMM d, y').format(session.scheduledAt),
                          style: const TextStyle(
                              fontSize: 12, color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Skill
                    Row(children: [
                      Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.school_outlined,
                            color: Colors.white, size: 15),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          session.skill,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 16),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 8),
                    Row(children: [
                      const Icon(Icons.access_time_rounded,
                          color: AppTheme.textSecondary, size: 14),
                      const SizedBox(width: 5),
                      Text(
                        DateFormat('EEEE • h:mm a').format(session.scheduledAt),
                        style: const TextStyle(
                            color: AppTheme.textSecondary, fontSize: 13),
                      ),
                    ]),
                    if (isUpcoming) ...[
                      const SizedBox(height: 10),
                      Row(children: [
                        const Icon(Icons.swipe_left_outlined,
                            color: AppTheme.textSecondary, size: 13),
                        const SizedBox(width: 4),
                        Text('Swipe left to cancel',
                            style: TextStyle(
                                color: AppTheme.textSecondary.withAlpha(160),
                                fontSize: 11)),
                      ]),
                    ],
                    if (!isUpcoming && !hasRated) ...[
                      const SizedBox(height: 14),
                      GestureDetector(
                        onTap: () =>
                            context.push('/rate/${session.sessionId}'),
                        child: Container(
                          height: 40,
                          decoration: BoxDecoration(
                            gradient: AppTheme.cyanGradient,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.star_outline_rounded,
                                  color: Colors.white, size: 16),
                              SizedBox(width: 6),
                              Text('Rate this session',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13)),
                            ],
                          ),
                        ),
                      ),
                    ],
                    if (!isUpcoming && hasRated) ...[
                      const SizedBox(height: 10),
                      const Row(children: [
                        Icon(Icons.check_circle_rounded,
                            color: AppTheme.success, size: 15),
                        SizedBox(width: 5),
                        Text('Rated',
                            style: TextStyle(
                                color: AppTheme.success,
                                fontSize: 12,
                                fontWeight: FontWeight.w600)),
                      ]),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
