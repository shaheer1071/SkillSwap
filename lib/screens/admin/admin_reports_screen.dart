import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../models/report_model.dart';
import '../../services/admin_service.dart';
import '../../utils/app_theme.dart';
import '../../widgets/empty_state.dart';

class AdminReportsScreen extends StatefulWidget {
  const AdminReportsScreen({super.key});
  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen>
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

  Future<void> _doAction(String title, String body, Color color,
      Future<void> Function() action) async {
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
    if (confirm == true) await action();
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
        title: const Text('Reports & Complaints'),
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
                Tab(text: 'Resolved'),
                Tab(text: 'Dismissed'),
              ],
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _ReportList(
            stream: _service.reportsStream(status: 'pending'),
            isPending: true,
            onResolve: (r) => _doAction(
              'Resolve Report',
              'Mark this report as resolved?',
              AppTheme.success,
              () => _service.resolveReport(r.id),
            ),
            onDismiss: (r) => _doAction(
              'Dismiss Report',
              'Dismiss this report as invalid?',
              const Color(0xFFF59E0B),
              () => _service.dismissReport(r.id),
            ),
            onDelete: (r) => _doAction(
              'Delete Report',
              'Permanently delete this report?',
              AppTheme.error,
              () => _service.deleteReport(r.id),
            ),
          ),
          _ReportList(
            stream: _service.reportsStream(status: 'resolved'),
            onDelete: (r) => _doAction(
              'Delete Report',
              'Permanently delete this report?',
              AppTheme.error,
              () => _service.deleteReport(r.id),
            ),
          ),
          _ReportList(
            stream: _service.reportsStream(status: 'dismissed'),
            onDelete: (r) => _doAction(
              'Delete Report',
              'Permanently delete this report?',
              AppTheme.error,
              () => _service.deleteReport(r.id),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Report list ────────────────────────────────────────────────────────────────
class _ReportList extends StatelessWidget {
  final Stream<List<ReportModel>> stream;
  final bool isPending;
  final void Function(ReportModel)? onResolve;
  final void Function(ReportModel)? onDismiss;
  final void Function(ReportModel) onDelete;

  const _ReportList({
    required this.stream,
    this.isPending = false,
    this.onResolve,
    this.onDismiss,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ReportModel>>(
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
        final reports = snap.data!;
        if (reports.isEmpty) {
          return const EmptyState(
            icon: Icons.flag_outlined,
            title: 'No reports here',
            subtitle: 'No reports in this category.',
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          itemCount: reports.length,
          itemBuilder: (_, i) => _ReportCard(
            report: reports[i],
            onResolve: onResolve != null ? () => onResolve!(reports[i]) : null,
            onDismiss: onDismiss != null ? () => onDismiss!(reports[i]) : null,
            onDelete: () => onDelete(reports[i]),
          ),
        );
      },
    );
  }
}

// ── Report card ────────────────────────────────────────────────────────────────
class _ReportCard extends StatelessWidget {
  final ReportModel report;
  final VoidCallback? onResolve;
  final VoidCallback? onDismiss;
  final VoidCallback onDelete;

  const _ReportCard({
    required this.report,
    this.onResolve,
    this.onDismiss,
    required this.onDelete,
  });

  Color get _statusColor => switch (report.status) {
        'resolved' => AppTheme.success,
        'dismissed' => const Color(0xFFF59E0B),
        _ => AppTheme.error,
      };

  Color get _typeColor => switch (report.type) {
        'skill' => const Color(0xFF0EA5E9),
        'chat' => AppTheme.secondary,
        _ => AppTheme.error,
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
                    // Header row
                    Row(children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: _typeColor.withAlpha(15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text('${report.type.toUpperCase()} REPORT',
                            style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                color: _typeColor)),
                      ),
                      const Spacer(),
                      Text(DateFormat('MMM d').format(report.createdAt),
                          style: const TextStyle(
                              fontSize: 11, color: AppTheme.textSecondary)),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: onDelete,
                        child: Container(
                          width: 28, height: 28,
                          decoration: BoxDecoration(
                            color: AppTheme.error.withAlpha(10),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                                color: AppTheme.error.withAlpha(50)),
                          ),
                          child: const Icon(Icons.delete_outline_rounded,
                              size: 14, color: AppTheme.error),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 10),
                    // Reporter → Reported
                    Row(children: [
                      const Icon(Icons.person_outline,
                          size: 13, color: AppTheme.textSecondary),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text('${report.reporterName} reported',
                            style: const TextStyle(
                                fontSize: 12, color: AppTheme.textSecondary)),
                      ),
                    ]),
                    const SizedBox(height: 4),
                    Row(children: [
                      const Icon(Icons.gpp_bad_outlined,
                          size: 13, color: AppTheme.error),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(report.reportedName,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 13)),
                      ),
                    ]),
                    const SizedBox(height: 8),
                    // Reason
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withAlpha(6)
                            : Colors.black.withAlpha(4),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '"${report.reason}"',
                        style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                            fontStyle: FontStyle.italic,
                            height: 1.4),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (onResolve != null || onDismiss != null) ...[
                      const SizedBox(height: 12),
                      Row(children: [
                        if (onResolve != null)
                          Expanded(
                            child: GestureDetector(
                              onTap: onResolve,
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
                                    Icon(Icons.check_circle_outline,
                                        size: 14, color: AppTheme.success),
                                    SizedBox(width: 4),
                                    Text('Resolve',
                                        style: TextStyle(
                                            fontSize: 12,
                                            color: AppTheme.success,
                                            fontWeight: FontWeight.w600)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        if (onResolve != null && onDismiss != null)
                          const SizedBox(width: 8),
                        if (onDismiss != null)
                          Expanded(
                            child: GestureDetector(
                              onTap: onDismiss,
                              child: Container(
                                height: 34,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF59E0B).withAlpha(12),
                                  borderRadius: BorderRadius.circular(9),
                                  border: Border.all(
                                      color: const Color(0xFFF59E0B)
                                          .withAlpha(60)),
                                ),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.remove_circle_outline,
                                        size: 14, color: Color(0xFFF59E0B)),
                                    SizedBox(width: 4),
                                    Text('Dismiss',
                                        style: TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFFF59E0B),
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
