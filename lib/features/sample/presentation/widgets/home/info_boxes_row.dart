import 'package:flutter/material.dart';

import '../../../../../core/services/translation_service.dart';

class InfoBoxesRow extends StatelessWidget {
  final int cycleDay;
  final String ovulationDay;
  final String ovulationMonth;
  final int daysLeft;
  final TranslationService translationService;

  const InfoBoxesRow({
    super.key,
    required this.cycleDay,
    required this.ovulationDay,
    required this.ovulationMonth,
    required this.daysLeft,
    required this.translationService,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildInfoBox(
          value: "$cycleDay",
          label: translationService.translate('fertility_days'),
          color: const Color(0xFF4CAF50),
        ),
        _buildInfoBox(
          value: ovulationDay,
          label: "$ovulationMonth\n${translationService.translate('ovulation')}",
          color: const Color(0xFF9C27B0),
        ),
        _buildInfoBox(
          value: "$daysLeft",
          label: translationService.translate('days_left'),
          color: const Color(0xFFF44336),
        ),
      ],
    );
  }

  Widget _buildInfoBox({
    required String value,
    required String label,
    required Color color,
  }) {
    return Container(
      width: 90,
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}