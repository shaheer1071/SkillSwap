import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../../models/activity_model.dart';
import '../../providers/activity_provider.dart';
import '../../utils/app_theme.dart';

class ActivityFeedScreen extends StatefulWidget {
  const ActivityFeedScreen({super.key});

  @override
  State<ActivityFeedScreen> createState() => _ActivityFeedScreenState();
}

class _ActivityFeedScreenState extends State<ActivityFeedScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ActivityProvider>().markAllRead();
    });
  }

  void _confirmClearAll(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Clear Activity',
            style: TextStyle(fontWeight: FontWeight.w700)),
        content: const Text('Delete all notifications? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel',
                style: TextStyle(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.error,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              await context.read<ActivityProvider>().clearAll();
            },
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activities = context.watch<ActivityProvider>().activities;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? AppTheme.darkBackground : AppTheme.background,
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1B4B),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Activity'),
        actions: [
          if (activities.isNotEmpty)
            IconButton(
              tooltip: 'Clear all',
              icon: const Icon(Icons.delete_sweep_rounded,
                  color: Colors.white),
              onPressed: () => _confirmClearAll(context),
            ),
        ],
      ),
      body: activities.isEmpty
          ? _EmptyFeed()
          : ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: activities.length,
              separatorBuilder: (_, __) => const Divider(
                height: 1,
                indent: 72,
                endIndent: 20,
              ),
              itemBuilder: (_, i) {
                final activity = activities[i];
                return Dismissible(
                  key: Key(activity.activityId),
                  direction: DismissDirection.endToStart,
                  onDismissed: (_) => context
                      .read<ActivityProvider>()
                      .deleteActivity(activity.activityId),
                  background: Container(
                    color: AppTheme.error,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 24),
                    child: const Icon(Icons.delete_outline_rounded,
                        color: Colors.white, size: 22),
                  ),
                  child: _ActivityTile(activity: activity),
                );
              },
            ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  final ActivityModel activity;
  const _ActivityTile({required this.activity});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final unread = !activity.isRead;

    return InkWell(
      onTap: () => context.read<ActivityProvider>().markRead(activity.activityId),
      child: Container(
        color: unread
            ? (isDark
                ? AppTheme.primary.withAlpha(18)
                : AppTheme.primary.withAlpha(8))
            : Colors.transparent,
        padding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon / Avatar
            Stack(
              children: [
                _ActivityAvatar(activity: activity),
                if (unread)
                  Positioned(
                    top: 0,
                    right: 0,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: AppTheme.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 14),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    activity.title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight:
                          unread ? FontWeight.w700 : FontWeight.w500,
                      color: isDark
                          ? AppTheme.darkTextPrimary
                          : AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    activity.body,
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark
                          ? AppTheme.darkTextSecondary
                          : AppTheme.textSecondary,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _formatTime(activity.createdAt),
                    style: TextStyle(
                      fontSize: 11,
                      color: unread
                          ? AppTheme.primary
                          : AppTheme.textSecondary,
                      fontWeight: unread
                          ? FontWeight.w600
                          : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return DateFormat('MMM d').format(dt);
  }
}

class _ActivityAvatar extends StatelessWidget {
  final ActivityModel activity;
  const _ActivityAvatar({required this.activity});

  @override
  Widget build(BuildContext context) {
    final config = _typeConfig(activity.type);

    if (activity.actorPhoto != null) {
      return Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: config.color.withAlpha(60), width: 2),
        ),
        child: ClipOval(
          child: CachedNetworkImage(
            imageUrl: activity.actorPhoto!,
            fit: BoxFit.cover,
            errorWidget: (_, __, ___) => _IconAvatar(config: config),
          ),
        ),
      );
    }

    if (activity.actorName != null) {
      return Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: config.color.withAlpha(20),
          border: Border.all(color: config.color.withAlpha(60), width: 2),
        ),
        child: Center(
          child: Text(
            activity.actorName![0].toUpperCase(),
            style: TextStyle(
              color: config.color,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ),
      );
    }

    return _IconAvatar(config: config);
  }

  _TypeConfig _typeConfig(String type) {
    switch (type) {
      case 'new_match':
        return const _TypeConfig(
            icon: Icons.people_alt_rounded, color: AppTheme.primary);
      case 'session_scheduled':
        return const _TypeConfig(
            icon: Icons.calendar_month_rounded, color: AppTheme.secondary);
      case 'skill_endorsed':
        return const _TypeConfig(
            icon: Icons.verified_rounded, color: AppTheme.success);
      case 'session_rated':
        return const _TypeConfig(
            icon: Icons.star_rounded, color: AppTheme.accent);
      case 'session_completed':
        return const _TypeConfig(
            icon: Icons.check_circle_rounded, color: AppTheme.success);
      default:
        return const _TypeConfig(
            icon: Icons.notifications_rounded, color: AppTheme.primary);
    }
  }
}

class _IconAvatar extends StatelessWidget {
  final _TypeConfig config;
  const _IconAvatar({required this.config});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: config.color.withAlpha(18),
      ),
      child: Icon(config.icon, color: config.color, size: 22),
    );
  }
}

class _TypeConfig {
  final IconData icon;
  final Color color;
  const _TypeConfig({required this.icon, required this.color});
}

class _EmptyFeed extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primary.withAlpha(60),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                )
              ],
            ),
            child: const Icon(Icons.notifications_outlined,
                color: Colors.white, size: 36),
          ),
          const SizedBox(height: 20),
          const Text('No activity yet',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3)),
          const SizedBox(height: 8),
          const Text(
            'Matches, sessions, and endorsements\nwill appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(
                color: AppTheme.textSecondary, fontSize: 14, height: 1.5),
          ),
        ],
      ),
    );
  }
}
