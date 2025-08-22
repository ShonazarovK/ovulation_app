import 'package:flutter/material.dart';

import '../../../data/models/symptom_model.dart';
import 'heatmap_wg.dart';



class HeatmapTab extends StatelessWidget {
  final List<SymptomModel> symptoms;

  const HeatmapTab({super.key, required this.symptoms});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SymptomHeatmap(symptoms: symptoms),
      ),
    );
  }
}