import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/message_model.dart';
import '../utils/app_theme.dart';

class ChatBubble extends StatelessWidget {
  final MessageModel message;
  final bool isMe;

  const ChatBubble({super.key, required this.message, required this.isMe});

  @override
  Widget build(BuildContext context) {
    if (message.type == 'session_request') {
      return _SessionRequestCard(message: message, isMe: isMe);
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.only(
        left: isMe ? 64 : 16,
        right: isMe ? 16 : 64,
        bottom: 4,
      ),
      child: Align(
        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: Column(
          crossAxisAlignment:
              isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                gradient: isMe ? AppTheme.primaryGradient : null,
                color: isMe
                    ? null
                    : (isDark
                        ? AppTheme.darkCard
                        : const Color(0xFFEEF2FF)),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(isMe ? 18 : 4),
                  bottomRight: Radius.circular(isMe ? 4 : 18),
                ),
                boxShadow: isMe
                    ? [
                        BoxShadow(
                          color: AppTheme.primary.withAlpha(40),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        )
                      ]
                    : null,
              ),
              child: Text(
                message.text,
                style: TextStyle(
                  color: isMe
                      ? Colors.white
                      : (isDark
                          ? AppTheme.darkTextPrimary
                          : AppTheme.textPrimary),
                  fontSize: 15,
                  height: 1.4,
                ),
              ),
            ),
            const SizedBox(height: 3),
            Text(
              DateFormat('h:mm a').format(message.timestamp),
              style: const TextStyle(
                  color: AppTheme.textSecondary, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }
}

class _SessionRequestCard extends StatelessWidget {
  final MessageModel message;
  final bool isMe;
  const _SessionRequestCard(
      {required this.message, required this.isMe});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Align(
        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.all(14),
          constraints: const BoxConstraints(maxWidth: 280),
          decoration: BoxDecoration(
            color: AppTheme.primary.withAlpha(8),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.primary.withAlpha(30)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.calendar_today_rounded,
                      color: Colors.white, size: 13),
                ),
                const SizedBox(width: 8),
                const Text('Session Request',
                    style: TextStyle(
                        color: AppTheme.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 13)),
              ]),
              const SizedBox(height: 8),
              if (message.sessionSkill?.isNotEmpty == true)
                Text('Skill: ${message.sessionSkill}',
                    style: const TextStyle(
                        fontSize: 13, color: AppTheme.textPrimary)),
              if (message.sessionDate != null)
                Text(
                  DateFormat('EEE, MMM d • h:mm a')
                      .format(message.sessionDate!),
                  style: const TextStyle(
                      fontSize: 12, color: AppTheme.textSecondary),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
