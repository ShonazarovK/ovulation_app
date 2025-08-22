import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../../../../core/services/translation_service.dart';
import '../../../domain/entities/user_settings.dart';
import 'calendar_Wg.dart';
import 'fertility_indicator.dart';
import 'info_boxes_row.dart';

class HomeContent extends StatelessWidget {
  final UserSettings settings;
  final DateTime selectedDay;
  final Function(DateTime, DateTime) onDaySelected;
  final TranslationService translationService;

  const HomeContent({
    super.key,
    required this.settings,
    required this.selectedDay,
    required this.onDaySelected,
    required this.translationService,
  });

  @override
  Widget build(BuildContext context) {
    final cycleDay = _calculateCycleDay(settings);
    final phase = _getPhase(cycleDay, settings);
    final fertilityLevel = _getFertilityLevel(cycleDay, settings);
    final ovulationDate = settings.lastPeriodDate.add(Duration(days: settings.periodLength + 14));
    final nextPeriodDate = settings.lastPeriodDate.add(Duration(days: settings.cycleLength));
    final daysLeft = nextPeriodDate.difference(DateTime.now()).inDays;

    return SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.10),
          CalendarWidget(
            settings: settings,
            selectedDay: selectedDay,
            onDaySelected: onDaySelected,
          ),
          _buildCycleInfo(cycleDay, phase),
          _buildFertilitySection(fertilityLevel, cycleDay, ovulationDate, daysLeft),
        ],
      ),
    );
  }

  Widget _buildCycleInfo(int cycleDay, String phase) {
    final translatedPhase = _translatePhase(phase);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: Column(
        children: [
          Text(
            "$cycleDay-${translationService.translate('day')}",
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            translatedPhase,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFertilitySection(
      double fertilityLevel,
      int cycleDay,
      DateTime ovulationDate,
      int daysLeft,
      ) {
    final ovulationDay = DateFormat('dd').format(ovulationDate);
    final ovulationMonth = DateFormat('MMM').format(ovulationDate);
    final fertilityText = _getFertilityText(fertilityLevel);
    final translatedFertilityText = _translateFertility(fertilityText);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 12,
            spreadRadius: 3,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            translationService.translate('pregnancy_chance'),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: const Color(0xFFE91E63),
            ),
          ),
          const SizedBox(height: 12),
          FertilityIndicator(
            fertilityLevel: fertilityLevel,
            fertilityText: translatedFertilityText,
          ),
          const SizedBox(height: 16),
          InfoBoxesRow(
            cycleDay: cycleDay,
            ovulationDay: ovulationDay,
            ovulationMonth: ovulationMonth,
            daysLeft: daysLeft,
            translationService: translationService,
          ),
        ],
      ),
    );
  }

  // Helper methods (same as original)
  int _calculateCycleDay(UserSettings settings) {
    final today = DateTime.now();
    final cycleStart = settings.lastPeriodDate;
    int currentDay = today.difference(cycleStart).inDays + 1;
    if (currentDay < 1) currentDay = 1;
    if (currentDay > settings.cycleLength) currentDay = settings.cycleLength;
    return currentDay;
  }

  String _getPhase(int cycleDay, UserSettings settings) {
    if (cycleDay <= settings.periodLength) return "Hayz davri";
    if (cycleDay <= settings.periodLength + 7) return "Follikulyar davr";
    if (cycleDay <= settings.periodLength + 14) return "Ovulyatsiya davri";
    return "Luteal davr";
  }

  double _getFertilityLevel(int cycleDay, UserSettings settings) {
    final ovulationDay = settings.periodLength + 14;
    if (cycleDay >= ovulationDay - 3 && cycleDay <= ovulationDay + 1) return 0.9;
    if (cycleDay >= ovulationDay - 5 && cycleDay < ovulationDay - 3) return 0.6;
    if (cycleDay > ovulationDay + 1 && cycleDay <= ovulationDay + 3) return 0.4;
    return 0.1;
  }

  String _getFertilityText(double level) {
    if (level > 0.8) return "Yuqori";
    if (level > 0.5) return "O'rtacha";
    if (level > 0.3) return "Past";
    return "Juda Past";
  }

  String _translatePhase(String phase) {
    switch (phase) {
      case "Hayz davri": return translationService.translate('period');
      case "Follikulyar davr": return translationService.translate('follicular');
      case "Ovulyatsiya davri": return translationService.translate('ovulation_phase');
      case "Luteal davr": return translationService.translate('luteal');
      default: return phase;
    }
  }

  String _translateFertility(String fertility) {
    switch (fertility) {
      case "Yuqori": return translationService.translate('high');
      case "O'rtacha": return translationService.translate('medium');
      case "Past": return translationService.translate('low');
      case "Juda Past": return translationService.translate('very_low');
      default: return fertility;
    }
  }
}