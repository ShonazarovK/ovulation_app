import 'package:flutter/material.dart';

import '../../../../../core/services/translation_service.dart';


class ChartLegend extends StatelessWidget {
  final Color periodColor;
  final Color fertileColor;
  final Color ovulationColor;
  final Color lineColor;
  final TranslationService translationService;

  const ChartLegend({
    super.key,
    required this.periodColor,
    required this.fertileColor,
    required this.ovulationColor,
    required this.lineColor,
    required this.translationService,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      alignment: WrapAlignment.center,
      children: [
        _legendItem(periodColor, translationService.translate('period')),
        _legendItem(fertileColor, translationService.translate('fertile')),
        _legendItem(ovulationColor, translationService.translate('ovulation')),
        _legendItem(lineColor, translationService.translate('temperature'), isLine: true),
      ],
    );
  }

  Widget _legendItem(Color color, String text, {bool isLine = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isLine)
            Container(
              width: 14,
              height: 2,
              color: color,
            )
          else
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: color.withOpacity(0.3),
                shape: BoxShape.rectangle,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}