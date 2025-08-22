import 'package:flutter/material.dart';

class FertilityIndicator extends StatelessWidget {
  final double fertilityLevel;
  final String fertilityText;
  static const primaryColor = Color(0xFFE91E63);

  const FertilityIndicator({
    super.key,
    required this.fertilityLevel,
    required this.fertilityText,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 130,
          height: 130,
          child: CircularProgressIndicator(
            value: fertilityLevel,
            strokeWidth: 12,
            backgroundColor: primaryColor.withOpacity(0.1),
            color: primaryColor,
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "${(fertilityLevel * 100).toStringAsFixed(0)}%",
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              fertilityText,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),
          ],
        ),
      ],
    );
  }
}