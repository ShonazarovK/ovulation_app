import 'package:evulation_tracker_app/features/sample/presentation/widgets/chart/responsive_chart.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart' show FlSpot;
import 'package:intl/intl.dart' show DateFormat;

import '../../../../../core/services/translation_service.dart' show TranslationService;
import '../../../data/models/symptom_model.dart' show SymptomModel;
import '../../../domain/entities/user_settings.dart' show UserSettings;
import 'chart_info_card.dart' show ChartInfoCard;



class ChartTab extends StatelessWidget {
  final List<SymptomModel> symptoms;
  final UserSettings settings;
  final TranslationService translationService;

  const ChartTab({
    super.key,
    required this.symptoms,
    required this.settings,
    required this.translationService,
  });

  List<FlSpot> _convertSymptomsToFlSpots(DateTime lastPeriodDate) {
    return symptoms.map((symptom) {
      final day = symptom.date.difference(lastPeriodDate).inDays + 1;
      return FlSpot(day.toDouble(), symptom.bbt);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final cycleLength = settings.cycleLength ?? 28;
    final periodLength = settings.periodLength ?? 5;
    final lastPeriodDate = settings.lastPeriodDate!;
    final bbtSpots = _convertSymptomsToFlSpots(lastPeriodDate);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildChartHeader(cycleLength),
          const SizedBox(height: 16),
          ResponsiveChart(
            bbtData: bbtSpots,
            cycleLength: cycleLength,
            periodLength: periodLength,
            lastPeriodDate: lastPeriodDate,
            translationService: translationService,
          ),
          const SizedBox(height: 20),
          _buildInfoCards(periodLength, lastPeriodDate),
        ],
      ),
    );
  }

  Widget _buildChartHeader(int cycleLength) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFFE91E63),
            const Color(0xFFE91E63).withOpacity(0.7)
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFE91E63).withOpacity(0.3),
            blurRadius: 15,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            translationService.translate('cycle_chart'),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              "$cycleLength ${translationService.translate('days')}",
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCards(int periodLength, DateTime lastPeriodDate) {
    final ovulationDay = periodLength + 14;
    final fertileStart = ovulationDay - 5;
    final fertileEnd = ovulationDay + 1;

    return Column(
      children: [
        ChartInfoCard(
          title: translationService.translate('fertile_days'),
          dateRange: "${_formatDate(fertileStart, lastPeriodDate)} - ${_formatDate(fertileEnd, lastPeriodDate)}",
          icon: Icons.favorite,
          color: const Color(0xFF4CAF50),
        ),
        const SizedBox(height: 12),
        ChartInfoCard(
          title: translationService.translate('ovulation_day'),
          dateRange: _formatDate(ovulationDay, lastPeriodDate),
          icon: Icons.circle,
          color: const Color(0xFFF44336),
        ),
      ],
    );
  }

  String _formatDate(int day, DateTime lastPeriodDate) {
    final date = lastPeriodDate.add(Duration(days: day));
    return DateFormat('dd MMM').format(date);
  }
}