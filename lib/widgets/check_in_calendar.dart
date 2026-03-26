import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/app_state.dart';

class CheckInCalendar extends StatefulWidget {
  const CheckInCalendar({super.key});

  @override
  State<CheckInCalendar> createState() => _CheckInCalendarState();
}

class _CheckInCalendarState extends State<CheckInCalendar> {
  late DateTime _currentMonth;
  late Set<String> _checkedDays;

  @override
  void initState() {
    super.initState();
    _currentMonth = DateTime.now();
    _checkedDays = _loadCheckedDays();
  }

  Set<String> _loadCheckedDays() {
    // In a real app, this would load from disk/database
    // For now, start with no checked days
    return {};
  }

  String _dateToString(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month && date.day == now.day;
  }

  bool _isCheckedIn(DateTime date) {
    return _checkedDays.contains(_dateToString(date));
  }

  void _checkInToday() {
    final today = DateTime.now();
    final todayStr = _dateToString(today);

    if (!_checkedDays.contains(todayStr)) {
      setState(() {
        _checkedDays.add(todayStr);
      });

      // Update streak in AppState
      context.read<AppState>().updateStreak();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Check-in recorded! Keep the streak alive!'),
          duration: Duration(seconds: 2),
          backgroundColor: Color(0xFF10B981),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.user;
    
    if (user == null) {
      return const SizedBox.shrink();
    }
    
    final daysInMonth =
        DateTime(_currentMonth.year, _currentMonth.month + 1, 0).day;
    final firstDayWeekday =
        DateTime(_currentMonth.year, _currentMonth.month, 1).weekday;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Month/Year Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                DateFormat('MMMM yyyy').format(_currentMonth),
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left_rounded),
                    onPressed: () {
                      setState(
                        () => _currentMonth =
                            DateTime(_currentMonth.year, _currentMonth.month - 1),
                      );
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right_rounded),
                    onPressed: () {
                      setState(
                        () => _currentMonth =
                            DateTime(_currentMonth.year, _currentMonth.month + 1),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),

        // Weekday Headers
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: GridView.count(
            crossAxisCount: 7,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.0,
            children: ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
                .map(
                  (day) => Center(
                    child: Text(
                      day,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.6),
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ),

        const SizedBox(height: 8),

        // Calendar Grid
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.0,
            ),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: firstDayWeekday - 1 + daysInMonth,
            itemBuilder: (context, index) {
              if (index < firstDayWeekday - 1) {
                return const SizedBox.shrink();
              }

              final day = index - (firstDayWeekday - 1) + 1;
              final date = DateTime(_currentMonth.year, _currentMonth.month, day);
              final checkedIn = _isCheckedIn(date);
              final today = _isToday(date);

              return Container(
                decoration: BoxDecoration(
                  color: checkedIn
                      ? const Color(0xFF10B981).withOpacity(0.2)
                      : const Color(0xFF111827).withOpacity(0.8),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: today
                        ? const Color(0xFFF97316)
                        : (checkedIn
                            ? const Color(0xFF10B981)
                            : Colors.white.withOpacity(0.08)),
                    width: today ? 2 : 1,
                  ),
                ),
                child: Stack(
                  children: [
                    Center(
                      child: Text(
                        '$day',
                        style: TextStyle(
                          color: checkedIn ? const Color(0xFF10B981) : Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    if (checkedIn)
                      Positioned(
                        top: 4,
                        right: 4,
                        child: Icon(
                          Icons.check_circle_rounded,
                          color: const Color(0xFF10B981),
                          size: 16,
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 18),

        // Check-in Button
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isCheckedIn(DateTime.now()) ? null : _checkInToday,
              icon: Icon(
                _isCheckedIn(DateTime.now())
                    ? Icons.check_circle_rounded
                    : Icons.add_circle_outline_rounded,
              ),
              label: Text(
                _isCheckedIn(DateTime.now())
                    ? 'Already checked in today ✓'
                    : 'Check in today',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: _isCheckedIn(DateTime.now())
                    ? const Color(0xFF10B981).withOpacity(0.3)
                    : const Color(0xFF3B82F6),
                foregroundColor: _isCheckedIn(DateTime.now())
                    ? const Color(0xFF10B981)
                    : Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                disabledMouseCursor: MouseCursor.defer,
              ),
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Streak Info
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF97316).withOpacity(0.12),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFF97316).withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Container(
                  height: 44,
                  width: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF97316).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.local_fire_department_rounded,
                    color: Color(0xFFF97316),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Current Streak',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.7),
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${user.streak} days',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF97316).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    '🔥 On fire!',
                    style: TextStyle(
                      color: Color(0xFFF97316),
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
