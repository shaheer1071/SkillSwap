import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../models/skill_model.dart';
import '../../services/admin_service.dart';
import '../../utils/app_theme.dart';
import '../../widgets/empty_state.dart';

class AdminSkillModerationScreen extends StatefulWidget {
  const AdminSkillModerationScreen({super.key});
  @override
  State<AdminSkillModerationScreen> createState() =>
      _AdminSkillModerationScreenState();
}

class _AdminSkillModerationScreenState
    extends State<AdminSkillModerationScreen>
    with SingleTickerProviderStateMixin {
  final _service = AdminService();
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _confirmAction(
      String title, String body, Color color, VoidCallback action) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel',
                style: TextStyle(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: color,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(title),
          ),
        ],
      ),
    );
    if (confirm == true) action();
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
        title: const Text('Skill Moderation'),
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
                  const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              tabs: const [
                Tab(text: 'Pending'),
                Tab(text: 'Approved'),
                Tab(text: 'Rejected'),
              ],
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _SkillList(
            stream: _service.skillsStream(status: 'pending'),
            isPending: true,
            onApprove: (s) => _confirmAction(
              'Approve Skill', 'Approve "${s.title}"?', AppTheme.success,
              () => _service.approveSkill(s.id),
            ),
            onReject: (s) => _confirmAction(
              'Reject Skill', 'Reject "${s.title}"?', AppTheme.error,
              () => _service.rejectSkill(s.id),
            ),
            onDelete: (s) => _confirmAction(
              'Delete Skill', 'Permanently delete "${s.title}"?', AppTheme.error,
              () => _service.deleteSkill(s.id),
            ),
          ),
          _SkillList(
            stream: _service.skillsStream(status: 'approved'),
            onDelete: (s) => _confirmAction(
              'Delete Skill', 'Permanently delete "${s.title}"?', AppTheme.error,
              () => _service.deleteSkill(s.id),
            ),
          ),
          _SkillList(
            stream: _service.skillsStream(status: 'rejected'),
            onApprove: (s) => _confirmAction(
              'Re-Approve Skill', 'Approve "${s.title}"?', AppTheme.success,
              () => _service.approveSkill(s.id),
            ),
            onDelete: (s) => _confirmAction(
              'Delete Skill', 'Permanently delete "${s.title}"?', AppTheme.error,
              () => _service.deleteSkill(s.id),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Skill list ─────────────────────────────────────────────────────────────────
class _SkillList extends StatelessWidget {
  final Stream<List<SkillModel>> stream;
  final bool isPending;
  final void Function(SkillModel)? onApprove;
  final void Function(SkillModel)? onReject;
  final void Function(SkillModel) onDelete;

  const _SkillList({
    required this.stream,
    this.isPending = false,
    this.onApprove,
    this.onReject,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<SkillModel>>(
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
        final skills = snap.data!;
        if (skills.isEmpty) {
          return const EmptyState(
            icon: Icons.layers_outlined,
            title: 'No skills here',
            subtitle: 'No skills in this category right now.',
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          itemCount: skills.length,
          itemBuilder: (_, i) => _SkillCard(
            skill: skills[i],
            onApprove: onApprove != null ? () => onApprove!(skills[i]) : null,
            onReject: onReject != null ? () => onReject!(skills[i]) : null,
            onDelete: () => onDelete(skills[i]),
          ),
        );
      },
    );
  }
}

// ── Skill card ─────────────────────────────────────────────────────────────────
class _SkillCard extends StatelessWidget {
  final SkillModel skill;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;
  final VoidCallback onDelete;

  const _SkillCard({
    required this.skill,
    this.onApprove,
    this.onReject,
    required this.onDelete,
  });

  Color get _statusColor => switch (skill.status) {
        'approved' => AppTheme.success,
        'rejected' => AppTheme.error,
        _ => const Color(0xFFF59E0B),
      };

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
            // Status accent bar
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
                        child: Text(skill.status.toUpperCase(),
                            style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: _statusColor)),
                      ),
                      if (skill.category.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withAlpha(12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(skill.category,
                              style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.primary)),
                        ),
                      ],
                      const Spacer(),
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
                    Text(skill.title,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 15)),
                    if (skill.description.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(skill.description,
                          style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondary,
                              height: 1.4),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis),
                    ],
                    const SizedBox(height: 8),
                    Row(children: [
                      const Icon(Icons.person_outline,
                          size: 12, color: AppTheme.textSecondary),
                      const SizedBox(width: 4),
                      Text('by ${skill.userName}',
                          style: const TextStyle(
                              fontSize: 11, color: AppTheme.textSecondary)),
                      const Spacer(),
                      Text(
                          DateFormat('MMM d, y').format(skill.createdAt),
                          style: const TextStyle(
                              fontSize: 11, color: AppTheme.textSecondary)),
                    ]),
                    if (onApprove != null || onReject != null) ...[
                      const SizedBox(height: 12),
                      Row(children: [
                        if (onApprove != null)
                          Expanded(
                            child: GestureDetector(
                              onTap: onApprove,
                              child: Container(
                                height: 34,
                                decoration: BoxDecoration(
                                  color: AppTheme.success.withAlpha(12),
                                  borderRadius: BorderRadius.circular(9),
                                  border: Border.all(
                                      color: AppTheme.success.withAlpha(60)),
                                ),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.check_rounded,
                                        size: 14, color: AppTheme.success),
                                    SizedBox(width: 4),
                                    Text('Approve',
                                        style: TextStyle(
                                            fontSize: 12,
                                            color: AppTheme.success,
                                            fontWeight: FontWeight.w600)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        if (onApprove != null && onReject != null)
                          const SizedBox(width: 8),
                        if (onReject != null)
                          Expanded(
                            child: GestureDetector(
                              onTap: onReject,
                              child: Container(
                                height: 34,
                                decoration: BoxDecoration(
                                  color: AppTheme.error.withAlpha(10),
                                  borderRadius: BorderRadius.circular(9),
                                  border: Border.all(
                                      color: AppTheme.error.withAlpha(50)),
                                ),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.close_rounded,
                                        size: 14, color: AppTheme.error),
                                    SizedBox(width: 4),
                                    Text('Reject',
                                        style: TextStyle(
                                            fontSize: 12,
                                            color: AppTheme.error,
                                            fontWeight: FontWeight.w600)),
                                  ],
                                ),
                              ),
                            ),
                          ),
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
