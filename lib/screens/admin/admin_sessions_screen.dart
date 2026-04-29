import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../models/session_model.dart';
import '../../services/admin_service.dart';
import '../../utils/app_theme.dart';
import '../../widgets/empty_state.dart';

class AdminSessionsScreen extends StatefulWidget {
  const AdminSessionsScreen({super.key});
  @override
  State<AdminSessionsScreen> createState() => _AdminSessionsScreenState();
}

class _AdminSessionsScreenState extends State<AdminSessionsScreen>
    with SingleTickerProviderStateMixin {
  final _service = AdminService();
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _confirmCancel(SessionModel s) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Cancel Session',
            style: TextStyle(fontWeight: FontWeight.w700)),
        content: const Text('Mark this session as cancelled?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep',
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
    if (confirm == true) await _service.cancelSession(s.sessionId);
  }

  Future<void> _confirmDelete(SessionModel s) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Session',
            style: TextStyle(fontWeight: FontWeight.w700)),
        content: const Text(
            'Permanently delete this session? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel',
                style: TextStyle(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.error,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm == true) await _service.deleteSession(s.sessionId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1B4B),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => context.pop(),
        ),
        title: const Text('Session Monitor'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(15),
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
              unselectedLabelColor: Colors.white.withAlpha(150),
              dividerColor: Colors.transparent,
              padding: const EdgeInsets.all(4),
              labelStyle:
                  const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
              tabs: const [
                Tab(text: 'All'),
                Tab(text: 'Upcoming'),
                Tab(text: 'Done'),
                Tab(text: 'Cancelled'),
              ],
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _SessionList(
            stream: _service.sessionsStream(),
            service: _service,
            onCancel: _confirmCancel,
            onDelete: _confirmDelete,
          ),
          _SessionList(
            stream: _service.sessionsStream(status: 'upcoming'),
            service: _service,
            onCancel: _confirmCancel,
            onDelete: _confirmDelete,
          ),
          _SessionList(
            stream: _service.sessionsStream(status: 'completed'),
            service: _service,
            onDelete: _confirmDelete,
          ),
          _SessionList(
            stream: _service.sessionsStream(status: 'cancelled'),
            service: _service,
            onDelete: _confirmDelete,
          ),
        ],
      ),
    );
  }
}

// ── Session list ───────────────────────────────────────────────────────────────
class _SessionList extends StatelessWidget {
  final Stream<List<SessionModel>> stream;
  final AdminService service;
  final Future<void> Function(SessionModel)? onCancel;
  final Future<void> Function(SessionModel) onDelete;

  const _SessionList({
    required this.stream,
    required this.service,
    this.onCancel,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<SessionModel>>(
      stream: stream,
      builder: (context, snap) {
        if (snap.hasError) {
          return Center(
            child: Text('Error: ${snap.error}',
                style: const TextStyle(color: AppTheme.error)),
          );
        }
        if (!snap.hasData) {
          return const Center(
              child: CircularProgressIndicator(color: AppTheme.primary));
        }
        final sessions = snap.data!;
        if (sessions.isEmpty) {
          return const EmptyState(
            icon: Icons.calendar_month_outlined,
            title: 'No sessions here',
            subtitle: 'No sessions in this category.',
          );
        }
        // Resolve participant names once per list
        final allUids =
            sessions.expand((s) => s.participants).toSet().toList();
        return FutureBuilder<Map<String, String>>(
          future: service.resolveUserNames(allUids),
          builder: (context, nameSnap) {
            final names = nameSnap.data ?? {};
            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              itemCount: sessions.length,
              itemBuilder: (_, i) => _SessionCard(
                session: sessions[i],
                userNames: names,
                onCancel: sessions[i].status == 'upcoming' && onCancel != null
                    ? () => onCancel!(sessions[i])
                    : null,
                onDelete: () => onDelete(sessions[i]),
              ),
            );
          },
        );
      },
    );
  }
}

// ── Session card ───────────────────────────────────────────────────────────────
class _SessionCard extends StatelessWidget {
  final SessionModel session;
  final Map<String, String> userNames;
  final VoidCallback? onCancel;
  final VoidCallback onDelete;

  const _SessionCard({
    required this.session,
    required this.userNames,
    this.onCancel,
    required this.onDelete,
  });

  Color get _statusColor => switch (session.status) {
        'upcoming' => AppTheme.primary,
        'completed' => AppTheme.success,
        _ => AppTheme.error,
      };

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final participantNames = session.participants
        .map((uid) => userNames[uid] ?? uid.substring(0, 6))
        .join(' & ');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCard : AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: isDark ? AppTheme.darkDivider : AppTheme.divider),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withAlpha(4),
              blurRadius: 6,
              offset: const Offset(0, 2))
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Container(
              width: 5,
              decoration: BoxDecoration(
                color: _statusColor,
                borderRadius:
                    const BorderRadius.horizontal(left: Radius.circular(16)),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 9, vertical: 3),
                        decoration: BoxDecoration(
                          color: _statusColor.withAlpha(15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(session.status.toUpperCase(),
                            style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: _statusColor)),
                      ),
                      const Spacer(),
                      Text(
                          DateFormat('MMM d, y')
                              .format(session.scheduledAt),
                          style: const TextStyle(
                              fontSize: 11, color: AppTheme.textSecondary)),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: onDelete,
                        child: Container(
                          width: 30, height: 30,
                          decoration: BoxDecoration(
                            color: AppTheme.error.withAlpha(10),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                                color: AppTheme.error.withAlpha(50)),
                          ),
                          child: const Icon(Icons.delete_outline_rounded,
                              size: 15, color: AppTheme.error),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 10),
                    Row(children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.school_outlined,
                            color: Colors.white, size: 13),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(session.skill,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 15)),
                      ),
                    ]),
                    const SizedBox(height: 8),
                    Row(children: [
                      const Icon(Icons.people_outline,
                          size: 13, color: AppTheme.textSecondary),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          participantNames.isNotEmpty
                              ? participantNames
                              : 'Unknown participants',
                          style: const TextStyle(
                              fontSize: 12, color: AppTheme.textSecondary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ]),
                    const SizedBox(height: 5),
                    Row(children: [
                      const Icon(Icons.access_time_rounded,
                          size: 13, color: AppTheme.textSecondary),
                      const SizedBox(width: 5),
                      Text(
                          DateFormat('EEEE • h:mm a')
                              .format(session.scheduledAt),
                          style: const TextStyle(
                              fontSize: 12, color: AppTheme.textSecondary)),
                    ]),
                    if (onCancel != null) ...[
                      const SizedBox(height: 12),
                      Center(
                        child: GestureDetector(
                          onTap: onCancel,
                          child: Container(
                            height: 34,
                            width: 170,
                            decoration: BoxDecoration(
                              color: AppTheme.error.withAlpha(10),
                              borderRadius: BorderRadius.circular(9),
                              border: Border.all(
                                  color: AppTheme.error.withAlpha(50)),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.cancel_outlined,
                                    size: 14, color: AppTheme.error),
                                SizedBox(width: 6),
                                Text('Cancel Session',
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: AppTheme.error,
                                        fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ),
                      ),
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
