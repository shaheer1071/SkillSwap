import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/chat_provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/skill_chip.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/app_loading.dart';

class DiscoveryScreen extends StatelessWidget {
  const DiscoveryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final matches = context.watch<UserProvider>().matches;
    final isLoading = context.watch<UserProvider>().isLoading;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Discover'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => context.go('/home'),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withAlpha(12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.tune_rounded,
                    size: 18, color: AppTheme.primary),
              ),
              onPressed: () {},
            ),
          ),
        ],
      ),
      body: isLoading
          ? const AppLoading(message: 'Finding your matches...')
          : matches.isEmpty
              ? EmptyState(
                  icon: Icons.people_outline,
                  title: 'No matches yet',
                  subtitle:
                      'Add skills to your profile — teaching and learning — to get matched.',
                  actionLabel: 'Edit Profile',
                  onAction: () => context.go('/edit-profile'),
                )
              : Column(
                  children: [
                    // Stats bar
                    Container(
                      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.auto_awesome,
                              color: Colors.white, size: 16),
                          const SizedBox(width: 8),
                          Text(
                            '${matches.length} bidirectional match${matches.length == 1 ? '' : 'es'} found',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                        itemCount: matches.length,
                        itemBuilder: (_, i) =>
                            _MatchCard(match: matches[i], rank: i + 1),
                      ),
                    ),
                  ],
                ),
    );
  }
}

class _MatchCard extends StatelessWidget {
  final dynamic match;
  final int rank;
  const _MatchCard({required this.match, required this.rank});

  @override
  Widget build(BuildContext context) {
    final u = match.userDetails;
    if (u == null) return const SizedBox();

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.divider),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(6),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Stack(
                  children: [
                    Container(
                      width: 58,
                      height: 58,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppTheme.primaryGradient,
                      ),
                      child: ClipOval(
                        child: u.photoUrl != null
                            ? CachedNetworkImage(
                                imageUrl: u.photoUrl!, fit: BoxFit.cover)
                            : Center(
                                child: Text(
                                  u.name.isNotEmpty
                                      ? u.name[0].toUpperCase()
                                      : '?',
                                  style: const TextStyle(
                                      fontSize: 24,
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                      ),
                    ),
                    if (rank <= 3)
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: rank == 1
                                ? const Color(0xFFFBBF24)
                                : rank == 2
                                    ? const Color(0xFF94A3B8)
                                    : const Color(0xFFCD7C2F),
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: AppTheme.surface, width: 1.5),
                          ),
                          child: Center(
                            child: Text('$rank',
                                style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white)),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(u.name,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 16)),
                      const SizedBox(height: 2),
                      Row(children: [
                        const Icon(Icons.location_on_outlined,
                            size: 13, color: AppTheme.textSecondary),
                        const SizedBox(width: 2),
                        Text(u.city.isEmpty ? 'Pakistan' : u.city,
                            style: const TextStyle(
                                fontSize: 12,
                                color: AppTheme.textSecondary)),
                      ]),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(children: [
                      const Icon(Icons.star_rounded,
                          size: 15, color: Color(0xFFFBBF24)),
                      const SizedBox(width: 3),
                      Text(
                        u.rating > 0
                            ? u.rating.toStringAsFixed(1)
                            : 'New',
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 13),
                      ),
                    ]),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withAlpha(12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${match.score ?? 0} pts',
                        style: const TextStyle(
                            color: AppTheme.primary,
                            fontSize: 11,
                            fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Skills
          if (u.canTeach.isNotEmpty || u.wantToLearn.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
              child: Column(
                children: [
                  if (u.canTeach.isNotEmpty)
                    _SkillSection(
                      icon: Icons.lightbulb_outline,
                      color: AppTheme.accent,
                      label: 'Teaches',
                      skills: u.canTeach
                          .take(4)
                          .map<Widget>((s) => SkillChip(
                              label: s.skill, proficiency: s.proficiency))
                          .toList(),
                    ),
                  if (u.wantToLearn.isNotEmpty)
                    _SkillSection(
                      icon: Icons.school_outlined,
                      color: AppTheme.secondary,
                      label: 'Wants to learn',
                      skills: u.wantToLearn
                          .take(3)
                          .map<Widget>((s) => SkillChip(label: s))
                          .toList(),
                    ),
                ],
              ),
            ),

          // Action
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () async {
                      final myUid =
                          context.read<AuthStateProvider>().user!.uid;
                      final chatId = await context
                          .read<ChatProvider>()
                          .getOrCreateChat(myUid, u.uid);
                      if (context.mounted) context.push('/chat/$chatId');
                    },
                    child: Container(
                      height: 46,
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.chat_bubble_outline_rounded,
                              color: Colors.white, size: 16),
                          SizedBox(width: 8),
                          Text('Connect & Chat',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: () => _confirmRemove(context, u.uid),
                  child: Container(
                    height: 46,
                    width: 46,
                    decoration: BoxDecoration(
                      color: AppTheme.error.withAlpha(15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.error.withAlpha(60)),
                    ),
                    child: const Icon(Icons.person_remove_outlined,
                        color: AppTheme.error, size: 18),
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: () => context.push('/schedule/${u.uid}'),
                  child: Container(
                    height: 46,
                    width: 46,
                    decoration: BoxDecoration(
                      color: AppTheme.secondary.withAlpha(15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: AppTheme.secondary.withAlpha(60)),
                    ),
                    child: const Icon(Icons.calendar_today_outlined,
                        color: AppTheme.secondary, size: 18),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _confirmRemove(BuildContext context, String matchedUid) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Remove Match',
            style: TextStyle(fontWeight: FontWeight.w700)),
        content: const Text(
            'Remove this person from your matches? You can re-match by updating your profile skills.'),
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
              await context.read<UserProvider>().removeMatch(matchedUid);
            },
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }
}

class _SkillSection extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final List<Widget> skills;
  const _SkillSection(
      {required this.icon,
      required this.color,
      required this.label,
      required this.skills});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, size: 14, color: color),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                Text('$label:',
                    style: TextStyle(
                        fontSize: 12,
                        color: color,
                        fontWeight: FontWeight.w600)),
                ...skills,
              ],
            ),
          ),
        ],
      ),
    );
  }
}
