import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/session_provider.dart';
import '../../providers/activity_provider.dart';
import '../../services/activity_service.dart';
import '../../services/firestore_service.dart';
import '../../utils/app_theme.dart';

class RateSessionScreen extends StatefulWidget {
  final String sessionId;
  const RateSessionScreen({super.key, required this.sessionId});
  @override
  State<RateSessionScreen> createState() => _RateSessionScreenState();
}

class _RateSessionScreenState extends State<RateSessionScreen> {
  final _activityService = ActivityService();
  final _firestoreService = FirestoreService();
  double _stars = 4;
  final _commentCtrl = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _loading = true);
    final sessions = context.read<SessionProvider>();
    final myUid = context.read<AuthStateProvider>().user!.uid;
    final session =
        sessions.sessions.firstWhere((s) => s.sessionId == widget.sessionId);
    final rateeUid = session.participants.firstWhere((p) => p != myUid);

    final ok = await sessions.submitRating(
      sessionId: widget.sessionId,
      raterId: myUid,
      rateeUid: rateeUid,
      stars: _stars,
      comment: _commentCtrl.text.trim(),
    );

    if (!ok || !mounted) {
      setState(() => _loading = false);
      return;
    }

    // Write activity for the rated user
    final me = await _firestoreService.getUser(myUid);
    await _activityService.writeActivity(
      targetUid: rateeUid,
      type: 'session_rated',
      title: '${me?.name ?? 'Someone'} rated your session',
      body:
          '${_stars.toInt()}/5 stars for your ${session.skill} session${_commentCtrl.text.trim().isNotEmpty ? ' — "${_commentCtrl.text.trim()}"' : ''}',
      actorUid: myUid,
      actorName: me?.name,
      actorPhoto: me?.photoUrl,
      metadata: {'stars': _stars, 'skill': session.skill},
    );

    if (mounted) {
      await context.read<ActivityProvider>().showLocalNotification(
            title: 'Rating submitted!',
            body: 'Your feedback helps the SkillSwap community.',
          );
    }

    setState(() => _loading = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Rating submitted! Thank you.'),
            backgroundColor: AppTheme.secondary),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBackground : AppTheme.background,
      appBar: AppBar(
        backgroundColor: isDark ? AppTheme.darkSurface : AppTheme.surface,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => context.pop(),
        ),
        title: const Text('Rate Session'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 16),

            // Trophy icon with gradient background
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFBBF24), Color(0xFFF59E0B)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFBBF24).withAlpha(80),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(Icons.emoji_events_rounded,
                  size: 44, color: Colors.white),
            ),

            const SizedBox(height: 20),
            Text('How was your session?',
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              'Your honest feedback helps the SkillSwap community.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 36),

            // Stars
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (i) {
                return GestureDetector(
                  onTap: () => setState(() => _stars = i + 1.0),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(horizontal: 7),
                    child: Icon(
                      i < _stars ? Icons.star_rounded : Icons.star_border_rounded,
                      size: 48,
                      color: i < _stars
                          ? const Color(0xFFFBBF24)
                          : AppTheme.textSecondary,
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 8),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFFBBF24).withAlpha(18),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _starLabel(_stars.toInt()),
                style: const TextStyle(
                    color: Color(0xFFF59E0B),
                    fontWeight: FontWeight.w600,
                    fontSize: 13),
              ),
            ),

            const SizedBox(height: 28),
            TextField(
              controller: _commentCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Leave an optional comment...',
              ),
            ),

            const SizedBox(height: 28),
            GestureDetector(
              onTap: _loading ? null : _submit,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 52,
                decoration: BoxDecoration(
                  gradient: _loading
                      ? const LinearGradient(
                          colors: [Color(0xFFCBD5E1), Color(0xFFCBD5E1)])
                      : AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: _loading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                      : const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.send_rounded,
                                color: Colors.white, size: 18),
                            SizedBox(width: 8),
                            Text('Submit Rating',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15)),
                          ],
                        ),
                ),
              ),
            ),

            const SizedBox(height: 12),
            TextButton(
              onPressed: () => context.pop(),
              child: const Text('Skip for now',
                  style: TextStyle(
                      color: AppTheme.textSecondary, fontSize: 13)),
            ),
          ],
        ),
      ),
    );
  }

  String _starLabel(int stars) {
    switch (stars) {
      case 1:
        return 'Poor';
      case 2:
        return 'Fair';
      case 3:
        return 'Good';
      case 4:
        return 'Great';
      case 5:
        return 'Excellent!';
      default:
        return '';
    }
  }
}
