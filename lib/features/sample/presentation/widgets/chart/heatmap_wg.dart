import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../data/models/symptom_model.dart';

class SymptomHeatmap extends StatelessWidget {
  final List<SymptomModel> symptoms;

  const SymptomHeatmap({super.key, required this.symptoms});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final focusedDay = DateTime(now.year, now.month, now.day);
    final firstDay = DateTime(now.year - 1, now.month, now.day);
    final lastDay = DateTime(now.year + 1, now.month, now.day);

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: TableCalendar(
        firstDay: firstDay,
        lastDay: lastDay,
        focusedDay: focusedDay,
        calendarFormat: CalendarFormat.month,
        calendarStyle: const CalendarStyle(
          todayDecoration: BoxDecoration(
            color: Colors.pink,
            shape: BoxShape.circle,
          ),
          selectedDecoration: BoxDecoration(
            color: Colors.blue,
            shape: BoxShape.circle,
          ),
        ),
        headerStyle: const HeaderStyle(
          formatButtonVisible: false,
          titleCentered: true,
        ),
        calendarBuilders: CalendarBuilders(
          markerBuilder: (context, day, events) {
            final daySymptoms = symptoms.where((s) =>
            s.date.day == day.day &&
                s.date.month == day.month &&
                s.date.year == day.year
            ).toList();

            if (daySymptoms.isEmpty) return null;

            final hasImportant = daySymptoms.any((s) =>
            s.hasSpotting || s.cervicalMucus == 'Tuxum oqi kabi'
            );

            return Positioned(
              bottom: 1,
              child: Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: hasImportant ? Colors.red : Colors.green,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    daySymptoms.length.toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        onDaySelected: (selectedDay, focusedDay) {
          final selectedSymptoms = symptoms.where((s) =>
          s.date.day == selectedDay.day &&
              s.date.month == selectedDay.month &&
              s.date.year == selectedDay.year
          ).toList();

          if (selectedSymptoms.isNotEmpty) {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: Text('${selectedDay.day}.${selectedDay.month}.${selectedDay.year}'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final symptom in selectedSymptoms)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Bazal harorat: ${symptom.bbt}°C'),
                          Text('Bachadon shilliq qavati: ${symptom.cervicalMucus}'),
                          if (symptom.hasIntercourse)
                            const Text('Jinsiy aloqa: Ha'),
                          if (symptom.hasSpotting)
                            const Text('Mayda qon ketish: Ha'),
                          if (symptom.notes != null)
                            Text('Izoh: ${symptom.notes}'),
                          const Divider(),
                        ],
                      ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('OK'),
                  ),
                ],
              ),
            );
          }
        },
      ),
    );
  }
}