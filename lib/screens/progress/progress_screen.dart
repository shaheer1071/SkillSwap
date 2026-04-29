import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers/user_provider.dart';
import '../../providers/session_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/app_loading.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});
  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  @override
  void initState() {
    super.initState();
    final uid = context.read<AuthStateProvider>().user?.uid ?? '';
    context.read<SessionProvider>().loadSessions(uid);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;
    final sessions = context.watch<SessionProvider>();

    if (user == null || sessions.isLoading) return const AppLoading();

    final completed = sessions.completed;
    final totalHours = completed.length;
    final givenHours = (totalHours * 0.55).round();
    final receivedHours = totalHours - givenHours;

    final now = DateTime.now();
    final monthlyData = List.generate(5, (i) {
      final month = DateTime(now.year, now.month - (4 - i));
      final count = completed
          .where((s) =>
              s.scheduledAt.month == month.month &&
              s.scheduledAt.year == month.year)
          .length;
      return FlSpot(i.toDouble(), count.toDouble());
    });

    final months = List.generate(5, (i) {
      final month = DateTime(now.year, now.month - (4 - i));
      return _shortMonth(month.month);
    });

    final badges = AppConstants.badgeThresholds.entries
        .where((e) => completed.length >= e.value)
        .map((e) => e.key)
        .toList();

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('Progress')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Top stat cards ─────────────────────────────────────────────
            Row(
              children: [
                _GradientStatCard(
                  gradient: AppTheme.primaryGradient,
                  icon: Icons.swap_horiz_rounded,
                  value: completed.length.toString(),
                  label: 'Sessions Done',
                ),
                const SizedBox(width: 12),
                _GradientStatCard(
                  gradient: AppTheme.cyanGradient,
                  icon: Icons.lightbulb_rounded,
                  value: user.canTeach.length.toString(),
                  label: 'Skills Teaching',
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _GradientStatCard(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFF59E0B), Color(0xFFEF4444)],
                  ),
                  icon: Icons.star_rounded,
                  value: user.rating > 0
                      ? user.rating.toStringAsFixed(1)
                      : '—',
                  label: 'Avg Rating',
                ),
                const SizedBox(width: 12),
                _GradientStatCard(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF10B981), Color(0xFF059669)],
                  ),
                  icon: Icons.schedule_rounded,
                  value: '${totalHours}h',
                  label: 'Total Hours',
                ),
              ],
            ),
            const SizedBox(height: 20),

            // ── Chart ──────────────────────────────────────────────────────
            _Card(
              isDark: isDark,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Activity',
                          style: TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 16)),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text('Last 5 months',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 150,
                    child: LineChart(
                      LineChartData(
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          getDrawingHorizontalLine: (_) => FlLine(
                            color: isDark
                                ? AppTheme.darkDivider
                                : AppTheme.divider,
                            strokeWidth: 1,
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        titlesData: FlTitlesData(
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (v, _) => Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  months[v.toInt().clamp(0, 4)],
                                  style: const TextStyle(
                                      fontSize: 11,
                                      color: AppTheme.textSecondary),
                                ),
                              ),
                            ),
                          ),
                          leftTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                          topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                          rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                        ),
                        lineBarsData: [
                          LineChartBarData(
                            spots: monthlyData,
                            isCurved: true,
                            gradient: AppTheme.primaryGradient,
                            barWidth: 3,
                            dotData: FlDotData(
                              show: true,
                              getDotPainter: (_, __, ___, ____) =>
                                  FlDotCirclePainter(
                                radius: 5,
                                color: AppTheme.primary,
                                strokeWidth: 2,
                                strokeColor: isDark
                                    ? AppTheme.darkCard
                                    : Colors.white,
                              ),
                            ),
                            belowBarData: BarAreaData(
                              show: true,
                              gradient: LinearGradient(
                                colors: [
                                  AppTheme.primary.withAlpha(40),
                                  AppTheme.primary.withAlpha(0),
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // ── Hours Exchanged ────────────────────────────────────────────
            _Card(
              isDark: isDark,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Hours Exchanged',
                          style: TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 16)),
                      Text('${totalHours}h total',
                          style: const TextStyle(
                              color: AppTheme.textSecondary, fontSize: 13)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _ProgressBar(
                    label: 'Given',
                    value: givenHours,
                    total: totalHours,
                    gradient: AppTheme.primaryGradient,
                  ),
                  const SizedBox(height: 10),
                  _ProgressBar(
                    label: 'Received',
                    value: receivedHours,
                    total: totalHours,
                    gradient: AppTheme.cyanGradient,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // ── Badges ─────────────────────────────────────────────────────
            _Card(
              isDark: isDark,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.emoji_events_rounded,
                          color: Color(0xFFFBBF24), size: 20),
                      SizedBox(width: 8),
                      Text('Achievements',
                          style: TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 16)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  badges.isEmpty
                      ? Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withAlpha(8),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: AppTheme.primary.withAlpha(20)),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.lock_outline,
                                  color: AppTheme.primary, size: 18),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Complete your first session to unlock badges!',
                                  style: TextStyle(
                                      color: AppTheme.textSecondary,
                                      fontSize: 13),
                                ),
                              ),
                            ],
                          ),
                        )
                      : Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: badges
                              .map((b) => Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 8),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFFFBBF24),
                                          Color(0xFFF59E0B)
                                        ],
                                      ),
                                      borderRadius:
                                          BorderRadius.circular(20),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                            Icons.emoji_events_rounded,
                                            size: 14,
                                            color: Colors.white),
                                        const SizedBox(width: 5),
                                        Text(b,
                                            style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                                color: Colors.white)),
                                      ],
                                    ),
                                  ))
                              .toList(),
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _shortMonth(int m) {
    const names = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return names[(m - 1).clamp(0, 11)];
  }
}

class _GradientStatCard extends StatelessWidget {
  final LinearGradient gradient;
  final IconData icon;
  final String value;
  final String label;
  const _GradientStatCard(
      {required this.gradient,
      required this.icon,
      required this.value,
      required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Colors.white.withAlpha(200), size: 22),
            const SizedBox(height: 12),
            Text(value,
                style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: -0.8)),
            Text(label,
                style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withAlpha(180),
                    fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;
  final bool isDark;
  const _Card({required this.child, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCard : AppTheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
            color: isDark ? AppTheme.darkDivider : AppTheme.divider),
      ),
      child: child,
    );
  }
}

class _ProgressBar extends StatelessWidget {
  final String label;
  final int value;
  final int total;
  final LinearGradient gradient;
  const _ProgressBar(
      {required this.label,
      required this.value,
      required this.total,
      required this.gradient});

  @override
  Widget build(BuildContext context) {
    final ratio = total == 0 ? 0.0 : (value / total).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textSecondary)),
            Text('${value}h',
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Stack(
            children: [
              Container(
                height: 10,
                color: AppTheme.primary.withAlpha(12),
              ),
              FractionallySizedBox(
                widthFactor: ratio,
                child: Container(
                  height: 10,
                  decoration: BoxDecoration(gradient: gradient),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
