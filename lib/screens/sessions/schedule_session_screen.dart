import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../providers/session_provider.dart';
import '../../providers/chat_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';

class ScheduleSessionScreen extends StatefulWidget {
  final String partnerId;
  const ScheduleSessionScreen({super.key, required this.partnerId});
  @override
  State<ScheduleSessionScreen> createState() => _ScheduleSessionScreenState();
}

class _ScheduleSessionScreenState extends State<ScheduleSessionScreen> {
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  String? _selectedTime;
  String _skill = '';
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Schedule Session')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Select Skill', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            TextField(
              decoration: const InputDecoration(hintText: 'e.g. Flutter, Python, Guitar...'),
              onChanged: (v) => setState(() => _skill = v),
            ),
            const SizedBox(height: 24),
            Text('Pick a Date', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            CalendarDatePicker(
              initialDate: _selectedDate,
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 60)),
              onDateChanged: (d) => setState(() => _selectedDate = d),
            ),
            const SizedBox(height: 8),
            Text('Available Time Slots', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: AppConstants.timeSlots.map((slot) {
                final selected = _selectedTime == slot;
                return GestureDetector(
                  onTap: () => setState(() => _selectedTime = slot),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: selected ? AppTheme.secondary : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(10),
                      border: selected ? null : Border.all(color: Colors.grey.shade300),
                    ),
                    child: Text(slot,
                        style: TextStyle(
                          color: selected ? Colors.white : AppTheme.textPrimary,
                          fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                        )),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: (_selectedTime == null || _skill.trim().isEmpty || _loading)
                  ? null
                  : _confirm,
              child: _loading
                  ? const SizedBox(height: 20, width: 20,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('Confirm Session'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirm() async {
    setState(() => _loading = true);
    final myUid = context.read<AuthStateProvider>().user!.uid;

    // Parse selected date + time
    final timeParts = _selectedTime!.split(':');
    final hour = int.parse(timeParts[0]);
    final minutePart = timeParts[1].split(' ');
    final minute = int.parse(minutePart[0]);
    final isPm = minutePart[1] == 'PM';
    final scheduledAt = DateTime(
      _selectedDate.year, _selectedDate.month, _selectedDate.day,
      isPm && hour != 12 ? hour + 12 : hour, minute,
    );

    final chatId = await context.read<ChatProvider>().getOrCreateChat(myUid, widget.partnerId);
    await context.read<SessionProvider>().scheduleSession(
      myUid: myUid,
      partnerUid: widget.partnerId,
      skill: _skill.trim(),
      scheduledAt: scheduledAt,
      chatId: chatId,
    );

    setState(() => _loading = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Session scheduled for ${DateFormat('MMM d, h:mm a').format(scheduledAt)}!'),
          backgroundColor: AppTheme.secondary,
        ),
      );
      context.pop();
    }
  }
}
