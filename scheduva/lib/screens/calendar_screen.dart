import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/theme/app_colors.dart';

enum CalendarEventType { opening, closing, renewal, milestone }

class _CalendarEvent {
  const _CalendarEvent({
    required this.date,
    required this.title,
    required this.scheme,
    required this.type,
  });

  final DateTime date;
  final String title;
  final String scheme;
  final CalendarEventType type;
}

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  static final List<_CalendarEvent> _events = [
    _CalendarEvent(
      date: DateTime(2027, 1, 5),
      title: 'Application Opens',
      scheme: 'Youth Skill Apprenticeship',
      type: CalendarEventType.opening,
    ),
    _CalendarEvent(
      date: DateTime(2027, 1, 15),
      title: 'Scholarship Renewal Due',
      scheme: 'National Scholarship Portal',
      type: CalendarEventType.renewal,
    ),
    _CalendarEvent(
      date: DateTime(2027, 1, 22),
      title: 'Document Verification Milestone',
      scheme: 'Urban Housing Grant',
      type: CalendarEventType.milestone,
    ),
    _CalendarEvent(
      date: DateTime(2027, 1, 31),
      title: 'Application Closes',
      scheme: 'Urban Housing Grant',
      type: CalendarEventType.closing,
    ),
    _CalendarEvent(
      date: DateTime(2027, 2, 10),
      title: 'Application Closes',
      scheme: 'Youth Skill Apprenticeship',
      type: CalendarEventType.closing,
    ),
    _CalendarEvent(
      date: DateTime(2027, 2, 12),
      title: 'Annual KYC Renewal',
      scheme: 'Citizen Health Shield',
      type: CalendarEventType.renewal,
    ),
    _CalendarEvent(
      date: DateTime(2027, 2, 20),
      title: 'Enrollment Closes',
      scheme: 'Crop Insurance Shield',
      type: CalendarEventType.closing,
    ),
    _CalendarEvent(
      date: DateTime(2027, 3, 1),
      title: 'New Cycle Opens',
      scheme: 'Women Entrepreneurship Fund',
      type: CalendarEventType.opening,
    ),
    _CalendarEvent(
      date: DateTime(2027, 3, 15),
      title: 'Application Closes',
      scheme: 'Women Entrepreneurship Fund',
      type: CalendarEventType.closing,
    ),
    _CalendarEvent(
      date: DateTime(2027, 3, 31),
      title: 'Disbursement Milestone',
      scheme: 'Farmer Income Support Scheme',
      type: CalendarEventType.milestone,
    ),
  ];

  late DateTime _focusedMonth;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _focusedMonth = DateTime(2027, 1, 1);
  }

  void _changeMonth(int offset) {
    setState(() {
      _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + offset);
      _selectedDate = null;
    });
  }

  Color _typeColor(CalendarEventType type) {
    switch (type) {
      case CalendarEventType.opening:
        return AppColors.lightBlue;
      case CalendarEventType.closing:
        return AppColors.error;
      case CalendarEventType.renewal:
        return AppColors.warning;
      case CalendarEventType.milestone:
        return AppColors.success;
    }
  }

  String _typeLabel(CalendarEventType type) {
    switch (type) {
      case CalendarEventType.opening:
        return 'Opening';
      case CalendarEventType.closing:
        return 'Closing';
      case CalendarEventType.renewal:
        return 'Renewal';
      case CalendarEventType.milestone:
        return 'Milestone';
    }
  }

  List<_CalendarEvent> _eventsForDay(DateTime day) {
    return _events
        .where(
          (e) =>
              e.date.year == day.year &&
              e.date.month == day.month &&
              e.date.day == day.day,
        )
        .toList();
  }

  List<_CalendarEvent> _eventsForMonth(DateTime month) {
    return _events
        .where((e) => e.date.year == month.year && e.date.month == month.month)
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final monthLabel = DateFormat('MMMM yyyy').format(_focusedMonth);
    final daysInMonth =
        DateUtils.getDaysInMonth(_focusedMonth.year, _focusedMonth.month);
    final firstWeekdayOffset = _focusedMonth.weekday % 7; // Sun = 0
    final totalCells = firstWeekdayOffset + daysInMonth;

    final displayedEvents = _selectedDate != null
        ? _eventsForDay(_selectedDate!)
        : _eventsForMonth(_focusedMonth);

    return Scaffold(
      appBar: AppBar(title: const Text('Scheme Calendar')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Month Navigation Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        tooltip: 'Previous Month',
                        icon: const Icon(Icons.chevron_left_rounded),
                        onPressed: () => _changeMonth(-1),
                      ),
                      Text(
                        monthLabel,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: AppColors.navyBlue,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Next Month',
                        icon: const Icon(Icons.chevron_right_rounded),
                        onPressed: () => _changeMonth(1),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Weekday headers
                  const Row(
                    children: [
                      _WeekdayHeader('S'),
                      _WeekdayHeader('M'),
                      _WeekdayHeader('T'),
                      _WeekdayHeader('W'),
                      _WeekdayHeader('T'),
                      _WeekdayHeader('F'),
                      _WeekdayHeader('S'),
                    ],
                  ),
                  const SizedBox(height: 6),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: totalCells,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7,
                      mainAxisSpacing: 4,
                      crossAxisSpacing: 4,
                    ),
                    itemBuilder: (context, index) {
                      if (index < firstWeekdayOffset) {
                        return const SizedBox.shrink();
                      }
                      final dayNumber = index - firstWeekdayOffset + 1;
                      final date = DateTime(
                        _focusedMonth.year,
                        _focusedMonth.month,
                        dayNumber,
                      );
                      final dayEvents = _eventsForDay(date);
                      final isSelected = _selectedDate != null &&
                          _selectedDate!.year == date.year &&
                          _selectedDate!.month == date.month &&
                          _selectedDate!.day == date.day;

                      return InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () {
                          setState(() => _selectedDate = date);
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.navyBlue
                                : dayEvents.isNotEmpty
                                    ? AppColors.skyBlue
                                    : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '$dayNumber',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: dayEvents.isNotEmpty || isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w400,
                                  color: isSelected
                                      ? AppColors.white
                                      : AppColors.slateText,
                                ),
                              ),
                              if (dayEvents.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: dayEvents.take(3).map((e) {
                                    return Container(
                                      width: 5,
                                      height: 5,
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 1,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? AppColors.white
                                            : _typeColor(e.type),
                                        shape: BoxShape.circle,
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Legend
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: CalendarEventType.values.map((type) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _typeColor(type),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _typeLabel(type),
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
          const SizedBox(height: 20),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _selectedDate != null
                    ? DateFormat('d MMMM yyyy').format(_selectedDate!)
                    : 'Events in $monthLabel',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: AppColors.navyBlue,
                ),
              ),
              if (_selectedDate != null)
                TextButton(
                  onPressed: () => setState(() => _selectedDate = null),
                  child: const Text('Show Month'),
                ),
            ],
          ),
          const SizedBox(height: 8),

          if (displayedEvents.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Center(
                  child: Text('No scheme events scheduled for this selection.'),
                ),
              ),
            )
          else
            ...displayedEvents.map((event) {
              final color = _typeColor(event.type);
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${event.date.day}',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: color,
                          ),
                        ),
                        Text(
                          DateFormat('MMM').format(event.date).toUpperCase(),
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            color: color,
                          ),
                        ),
                      ],
                    ),
                  ),
                  title: Text(event.title, style: theme.textTheme.titleSmall),
                  subtitle: Text(event.scheme, style: theme.textTheme.bodySmall),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      _typeLabel(event.type),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _WeekdayHeader extends StatelessWidget {
  const _WeekdayHeader(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Center(
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.mutedText,
          ),
        ),
      ),
    );
  }
}
