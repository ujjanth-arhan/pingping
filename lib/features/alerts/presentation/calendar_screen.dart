import 'package:flutter/material.dart';
import 'package:pingping/features/alerts/domain/scheduled_alert.dart';
import 'package:pingping/features/alerts/presentation/alert_controller.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key, required this.controller});

  final AlertController controller;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  static const _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  late DateTime _visibleMonth;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    final today = DateTime.now();
    _selectedDate = DateTime(today.year, today.month, today.day);
    _visibleMonth = DateTime(today.year, today.month);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: AnimatedBuilder(
            animation: widget.controller,
            builder: (context, _) {
              final selectedAlerts = widget.controller.alerts
                  .where(
                    (alert) => _isSameDay(alert.scheduledAt, _selectedDate),
                  )
                  .toList();

              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 112),
                children: [
                  Text(
                    'Calendar',
                    style: Theme.of(context).textTheme.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          _MonthHeader(
                            label:
                                '${_monthNames[_visibleMonth.month - 1]} '
                                '${_visibleMonth.year}',
                            onPrevious: () => _changeMonth(-1),
                            onNext: () => _changeMonth(1),
                          ),
                          const _WeekdayHeader(),
                          _MonthGrid(
                            month: _visibleMonth,
                            selectedDate: _selectedDate,
                            alerts: widget.controller.alerts,
                            onSelected: (date) {
                              setState(() => _selectedDate = date);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    _selectedDateLabel,
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  if (selectedAlerts.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Row(
                          children: [
                            Icon(
                              Icons.event_available_outlined,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Text('No alerts scheduled for this day.'),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ...selectedAlerts.map(
                      (alert) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _CalendarAlertCard(
                          alert: alert,
                          onCancel: () => widget.controller.cancel(alert),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  String get _selectedDateLabel {
    return '${_monthNames[_selectedDate.month - 1]} '
        '${_selectedDate.day}, ${_selectedDate.year}';
  }

  void _changeMonth(int offset) {
    setState(() {
      _visibleMonth = DateTime(
        _visibleMonth.year,
        _visibleMonth.month + offset,
      );
      _selectedDate = DateTime(_visibleMonth.year, _visibleMonth.month);
    });
  }
}

class _MonthHeader extends StatelessWidget {
  const _MonthHeader({
    required this.label,
    required this.onPrevious,
    required this.onNext,
  });

  final String label;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          tooltip: 'Previous month',
          onPressed: onPrevious,
          icon: const Icon(Icons.chevron_left),
        ),
        Expanded(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        IconButton(
          tooltip: 'Next month',
          onPressed: onNext,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}

class _WeekdayHeader extends StatelessWidget {
  const _WeekdayHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final day in ['S', 'M', 'T', 'W', 'T', 'F', 'S'])
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(day, textAlign: TextAlign.center),
            ),
          ),
      ],
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.month,
    required this.selectedDate,
    required this.alerts,
    required this.onSelected,
  });

  final DateTime month;
  final DateTime selectedDate;
  final List<ScheduledAlert> alerts;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(month.year, month.month);
    final leadingSpaces = firstDay.weekday % 7;
    final dayCount = DateTime(month.year, month.month + 1, 0).day;
    final cellCount = ((leadingSpaces + dayCount + 6) ~/ 7) * 7;
    final today = DateTime.now();

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
      ),
      itemCount: cellCount,
      itemBuilder: (context, index) {
        final day = index - leadingSpaces + 1;
        if (day < 1 || day > dayCount) return const SizedBox.shrink();

        final date = DateTime(month.year, month.month, day);
        final isSelected = _isSameDay(date, selectedDate);
        final isToday = _isSameDay(date, today);
        final alertCount = alerts
            .where((alert) => _isSameDay(alert.scheduledAt, date))
            .length;
        final colors = Theme.of(context).colorScheme;

        return Semantics(
          button: true,
          selected: isSelected,
          label:
              '${month.month}/$day/${month.year}, '
              '$alertCount scheduled alerts',
          child: InkWell(
            onTap: () => onSelected(date),
            customBorder: const CircleBorder(),
            child: Container(
              margin: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? colors.primary : null,
                border: isToday && !isSelected
                    ? Border.all(color: colors.primary)
                    : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$day',
                    style: TextStyle(
                      color: isSelected ? colors.onPrimary : null,
                      fontWeight: isToday || isSelected
                          ? FontWeight.w700
                          : null,
                    ),
                  ),
                  const SizedBox(height: 2),
                  if (alertCount > 0)
                    Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSelected ? colors.onPrimary : colors.secondary,
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CalendarAlertCard extends StatelessWidget {
  const _CalendarAlertCard({required this.alert, required this.onCancel});

  final ScheduledAlert alert;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final time = TimeOfDay.fromDateTime(alert.scheduledAt).format(context);
    return Card(
      child: ListTile(
        leading: const Icon(Icons.notifications_active_outlined),
        title: Text(alert.title),
        subtitle: Text(time),
        trailing: IconButton(
          tooltip: 'Cancel alert',
          onPressed: onCancel,
          icon: const Icon(Icons.delete_outline),
        ),
      ),
    );
  }
}

bool _isSameDay(DateTime first, DateTime second) {
  return first.year == second.year &&
      first.month == second.month &&
      first.day == second.day;
}
