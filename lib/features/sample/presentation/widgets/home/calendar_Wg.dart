import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart' show DateFormat;
import '../../../domain/entities/user_settings.dart';

class CalendarWidget extends StatefulWidget {
  final UserSettings settings;
  final DateTime selectedDay;
  final Function(DateTime, DateTime) onDaySelected;

  const CalendarWidget({
    super.key,
    required this.settings,
    required this.selectedDay,
    required this.onDaySelected,
  });

  @override
  State<CalendarWidget> createState() => _CalendarWidgetState();
}

class _CalendarWidgetState extends State<CalendarWidget> {
  CalendarFormat _calendarFormat = CalendarFormat.twoWeeks;
  late DateTime _focusedDay;

  @override
  void initState() {
    super.initState();
    _focusedDay = widget.selectedDay;
  }

  @override
  void didUpdateWidget(CalendarWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!isSameDay(oldWidget.selectedDay, widget.selectedDay)) {
      setState(() {
        _focusedDay = widget.selectedDay;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final periodDates = _getPeriodDates(widget.settings);
    final fertileDates = _getFertileDates(widget.settings);
    final ovulationDates = _getOvulationDates(widget.settings);

    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: TableCalendar(
        firstDay: DateTime.utc(2023, 1, 1),
        lastDay: DateTime.utc(2026, 12, 31),
        focusedDay: _focusedDay,
        calendarFormat: _calendarFormat,
        rowHeight: 52,
        daysOfWeekHeight: 32,
        selectedDayPredicate: (day) => isSameDay(widget.selectedDay, day),
        onDaySelected: (selectedDay, focusedDay) {
          setState(() {
            _focusedDay = focusedDay;
          });
          widget.onDaySelected(selectedDay, focusedDay);
        },
        onFormatChanged: (format) {
          setState(() {
            _calendarFormat = format;
          });
        },
        onPageChanged: (focusedDay) {
          setState(() {
            _focusedDay = focusedDay;
          });
        },
        calendarStyle: CalendarStyle(
          markersMaxCount: 0,
          todayDecoration: BoxDecoration(
            color: Colors.yellow.withOpacity(0.7),
            shape: BoxShape.circle,
          ),
          selectedDecoration: const BoxDecoration(
            color: Colors.pink,
            shape: BoxShape.circle,
          ),
          weekendTextStyle: TextStyle(
            color: Colors.pink[300],
            fontWeight: FontWeight.bold,
          ),
          outsideDaysVisible: false,
          defaultTextStyle: const TextStyle(
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
          cellPadding: const EdgeInsets.all(0),
        ),
        headerStyle: HeaderStyle(
          formatButtonVisible: true,
          formatButtonShowsNext: false,
          formatButtonDecoration: BoxDecoration(
            color: Colors.pink,
            borderRadius: BorderRadius.circular(20),
          ),
          formatButtonTextStyle: const TextStyle(color: Colors.white),
          titleCentered: true,
          titleTextStyle: const TextStyle(
            color: Colors.pink,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
          leftChevronIcon: const Icon(Icons.chevron_left, color: Colors.pink),
          rightChevronIcon: const Icon(Icons.chevron_right, color: Colors.pink),
          headerPadding: const EdgeInsets.symmetric(vertical: 8),
          formatButtonPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          leftChevronPadding: const EdgeInsets.only(left: 12),
          rightChevronPadding: const EdgeInsets.only(right: 12),
        ),
        daysOfWeekStyle: DaysOfWeekStyle(
          weekdayStyle: TextStyle(
            color: Colors.grey[700],
            fontWeight: FontWeight.w600,
          ),
          weekendStyle: TextStyle(
            color: Colors.pink[300],
            fontWeight: FontWeight.bold,
          ),
        ),
        calendarBuilders: CalendarBuilders(
          defaultBuilder: (context, day, focusedDay) {
            return _buildDayCell(day, periodDates, fertileDates, ovulationDates);
          },
          todayBuilder: (context, day, focusedDay) {
            return _buildDayCell(day, periodDates, fertileDates, ovulationDates, isToday: true);
          },
          selectedBuilder: (context, day, focusedDay) {
            return _buildDayCell(day, periodDates, fertileDates, ovulationDates, isSelected: true);
          },
          outsideBuilder: (context, day, focusedDay) {
            return _buildDayCell(day, periodDates, fertileDates, ovulationDates, isOutside: true);
          },
          headerTitleBuilder: (context, day) {
            return Text(
              DateFormat.yMMMM().format(day),
              style: const TextStyle(
                color: Colors.pink,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildDayCell(
      DateTime day,
      List<DateTime> periodDates,
      List<DateTime> fertileDates,
      List<DateTime> ovulationDates, {
        bool isToday = false,
        bool isSelected = false,
        bool isOutside = false,
      }) {
    final isPeriod = periodDates.any((date) => isSameDay(date, day));
    final isFertile = fertileDates.any((date) => isSameDay(date, day));
    final isOvulation = ovulationDates.any((date) => isSameDay(date, day));

    Color backgroundColor = Colors.transparent;
    Color textColor = isOutside ? Colors.grey[400]! : Colors.black87;
    String? label;
    BoxDecoration? decoration;

    if (isOvulation) {
      backgroundColor = const Color(0xFFAB47BC);
      textColor = Colors.white;
      label = 'O';
    } else if (isFertile) {
      backgroundColor = const Color(0xFF66BB6A);
      textColor = Colors.white;
    } else if (isPeriod) {
      backgroundColor = const Color(0xFFFF5252);
      textColor = Colors.white;
    }

    if (isPeriod || isFertile || isOvulation) {
      decoration = BoxDecoration(
        color: backgroundColor,
        shape: BoxShape.circle,
      );
    }

    return SizedBox(
      height: 52,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: decoration ?? (isToday || isSelected
                ? BoxDecoration(
              color: isToday ? Colors.blue : Colors.pink,
              shape: BoxShape.circle,
            )
                : null),
            child: Center(
              child: Text(
                '${day.day}',
                style: TextStyle(
                  color: textColor,
                  fontWeight: isToday || isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          ),
          if (label != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                label,
                style: TextStyle(
                  color: textColor,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }

  List<DateTime> _getPeriodDates(UserSettings settings) {
    final periodDates = <DateTime>[];
    final startDate = settings.lastPeriodDate.subtract(Duration(days: settings.cycleLength * 3));
    final endDate = settings.lastPeriodDate.add(Duration(days: settings.cycleLength * 6));

    DateTime current = startDate;
    while (current.isBefore(endDate)) {
      for (int i = 0; i < settings.periodLength; i++) {
        periodDates.add(current.add(Duration(days: i)));
      }
      current = current.add(Duration(days: settings.cycleLength));
    }
    return periodDates;
  }

  List<DateTime> _getFertileDates(UserSettings settings) {
    final fertileDates = <DateTime>[];
    final startDate = settings.lastPeriodDate.subtract(Duration(days: settings.cycleLength * 3));
    final endDate = settings.lastPeriodDate.add(Duration(days: settings.cycleLength * 6));

    DateTime current = startDate;
    while (current.isBefore(endDate)) {
      final ovulationDay = current.add(Duration(days: settings.periodLength + 14));
      for (int i = -5; i <= 1; i++) {
        fertileDates.add(ovulationDay.add(Duration(days: i)));
      }
      current = current.add(Duration(days: settings.cycleLength));
    }
    return fertileDates;
  }

  List<DateTime> _getOvulationDates(UserSettings settings) {
    final ovulationDates = <DateTime>[];
    final startDate = settings.lastPeriodDate.subtract(Duration(days: settings.cycleLength * 3));
    final endDate = settings.lastPeriodDate.add(Duration(days: settings.cycleLength * 6));

    DateTime current = startDate;
    while (current.isBefore(endDate)) {
      ovulationDates.add(current.add(Duration(days: settings.periodLength + 14)));
      current = current.add(Duration(days: settings.cycleLength));
    }
    return ovulationDates;
  }
}