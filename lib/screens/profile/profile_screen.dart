import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../providers/user_provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/skill_chip.dart';
import '../../widgets/app_loading.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;
    final isLoading = context.watch<UserProvider>().isLoading;

    if (isLoading) return const AppLoading();

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: user == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: const BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.person_outline,
                          color: Colors.white, size: 40),
                    ),
                    const SizedBox(height: 20),
                    const Text('No profile yet',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    const Text('Complete your profile to start swapping skills',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppTheme.textSecondary)),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () => context.go('/edit-profile'),
                      child: const Text('Complete Profile'),
                    ),
                  ],
                ),
              ),
            )
          : CustomScrollView(
              slivers: [
                // ── Gradient Header ────────────────────────────────────────
                SliverToBoxAdapter(
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.bottomCenter,
                    children: [
                      Container(
                        height: 190,
                        decoration: const BoxDecoration(
                          gradient: AppTheme.heroGradient,
                        ),
                        child: Stack(
                          children: [
                            Positioned(
                              top: -40,
                              right: -40,
                              child: Container(
                                width: 180,
                                height: 180,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withAlpha(8),
                                ),
                              ),
                            ),
                            Positioned(
                              top: MediaQuery.of(context).padding.top + 12,
                              left: 0,
                              right: 0,
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const SizedBox(width: 56),
                                  const Text(
                                    'Profile',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                        Icons.settings_outlined,
                                        color: Colors.white),
                                    onPressed: () =>
                                        context.push('/settings'),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Avatar overlapping header
                      Positioned(
                        bottom: -52,
                        child: Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: AppTheme.background, width: 4),
                            gradient: AppTheme.primaryGradient,
                          ),
                          child: ClipOval(
                            child: user.photoUrl != null
                                ? CachedNetworkImage(
                                    imageUrl: user.photoUrl!,
                                    fit: BoxFit.cover)
                                : Center(
                                    child: Text(
                                      user.name.isNotEmpty
                                          ? user.name[0].toUpperCase()
                                          : '?',
                                      style: const TextStyle(
                                          fontSize: 40,
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Name & Bio ─────────────────────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 68, 20, 0),
                    child: Column(
                      children: [
                        Text(user.name,
                            style: Theme.of(context).textTheme.headlineMedium,
                            textAlign: TextAlign.center),
                        if (user.city.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.location_on_outlined,
                                  size: 14, color: AppTheme.textSecondary),
                              const SizedBox(width: 3),
                              Text(user.city,
                                  style:
                                      Theme.of(context).textTheme.bodyMedium),
                            ],
                          ),
                        ],
                        if (user.bio.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            user.bio,
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(height: 1.5),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                // ── Stats Row ──────────────────────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                    child: Row(
                      children: [
                        _Stat(
                          value: user.rating > 0
                              ? user.rating.toStringAsFixed(1)
                              : '—',
                          label: 'Rating',
                          icon: Icons.star_rounded,
                          color: AppTheme.accent,
                          bg: const Color(0xFFFEF3C7),
                        ),
                        const SizedBox(width: 10),
                        _Stat(
                          value: user.sessionsCount.toString(),
                          label: 'Sessions',
                          icon: Icons.swap_horiz_rounded,
                          color: AppTheme.primary,
                          bg: const Color(0xFFEEF2FF),
                        ),
                        const SizedBox(width: 10),
                        _Stat(
                          value: '${user.totalHours}h',
                          label: 'Hours',
                          icon: Icons.schedule_rounded,
                          color: AppTheme.secondary,
                          bg: const Color(0xFFE0F9FF),
                        ),
                      ],
                    ),
                  ),
                ),

                // ── Endorsements Summary ───────────────────────────────────
                if (user.totalEndorsements > 0)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: _Section(
                        icon: Icons.verified_rounded,
                        iconColor: AppTheme.success,
                        title: 'Endorsements',
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: user.endorsements.entries
                              .where((e) => e.value > 0)
                              .map((e) => _EndorsementBadge(
                                  skill: e.key, count: e.value))
                              .toList(),
                        ),
                      ),
                    ),
                  ),

                // ── Skills Offered ─────────────────────────────────────────
                if (user.canTeach.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                      child: _Section(
                        icon: Icons.lightbulb_outline,
                        iconColor: AppTheme.accent,
                        title: 'Skills I Teach',
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: user.canTeach
                              .map((s) => SkillChip(
                                  label: s.skill,
                                  proficiency: s.proficiency))
                              .toList(),
                        ),
                      ),
                    ),
                  ),

                // ── Skills Wanted ──────────────────────────────────────────
                if (user.wantToLearn.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                      child: _Section(
                        icon: Icons.school_outlined,
                        iconColor: AppTheme.secondary,
                        title: 'Skills I Want to Learn',
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: user.wantToLearn
                              .map((s) => SkillChip(label: s))
                              .toList(),
                        ),
                      ),
                    ),
                  ),

                // ── Action Buttons ─────────────────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                    child: Column(
                      children: [
                        GestureDetector(
                          onTap: () => context.push('/edit-profile'),
                          child: Container(
                            height: 52,
                            decoration: BoxDecoration(
                              gradient: AppTheme.primaryGradient,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.edit_outlined,
                                    color: Colors.white, size: 18),
                                SizedBox(width: 8),
                                Text('Edit Profile',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 15)),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: () => context.push('/progress'),
                          icon: const Icon(Icons.bar_chart_rounded, size: 18),
                          label: const Text('View Progress & Badges'),
                          style: OutlinedButton.styleFrom(
                              minimumSize: const Size(double.infinity, 52),
                              foregroundColor: AppTheme.primary,
                              side:
                                  const BorderSide(color: AppTheme.primary)),
                        ),
                      ],
                    ),
                  ),
                ),

                const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
              ],
            ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color color;
  final Color bg;
  const _Stat({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withAlpha(40)),
          boxShadow: [
            BoxShadow(
              color: color.withAlpha(20),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: color.withAlpha(25),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(height: 6),
            Text(value,
                style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: color,
                    letterSpacing: -0.5)),
            Text(label,
                style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}

class _EndorsementBadge extends StatelessWidget {
  final String skill;
  final int count;
  const _EndorsementBadge({required this.skill, required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppTheme.success.withAlpha(12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.success.withAlpha(60)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.verified_rounded,
              size: 13, color: AppTheme.success),
          const SizedBox(width: 5),
          Text(skill,
              style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.success,
                  fontWeight: FontWeight.w600)),
          const SizedBox(width: 5),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
            decoration: BoxDecoration(
              color: AppTheme.success.withAlpha(25),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text('$count',
                style: const TextStyle(
                    fontSize: 10,
                    color: AppTheme.success,
                    fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final Widget child;
  const _Section(
      {required this.icon,
      required this.iconColor,
      required this.title,
      required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCard : AppTheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
            color: isDark ? AppTheme.darkDivider : AppTheme.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, size: 16, color: iconColor),
            const SizedBox(width: 7),
            Text(title,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontSize: 15)),
          ]),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
