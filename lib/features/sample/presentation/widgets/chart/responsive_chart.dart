import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart' show FlSpot;
import 'package:syncfusion_flutter_charts/charts.dart' as sf;

import '../../../../../core/services/translation_service.dart' show TranslationService;
import 'chart_legend.dart';


class ResponsiveChart extends StatelessWidget {
  final List<FlSpot> bbtData;
  final int cycleLength;
  final int periodLength;
  final DateTime lastPeriodDate;
  final TranslationService translationService;

  const ResponsiveChart({
    super.key,
    required this.bbtData,
    required this.cycleLength,
    required this.periodLength,
    required this.lastPeriodDate,
    required this.translationService,
  });

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final isSmallScreen = mediaQuery.size.height < 600;
    final chartHeight = isSmallScreen ? 180.0 : 220.0;

    final ovulationDay = periodLength + 14;
    final fertileStart = ovulationDay - 5;
    final fertileEnd = ovulationDay + 1;

    final periodColor = const Color(0xFF9C27B0);
    final fertileColor = const Color(0xFF4CAF50);
    final ovulationColor = const Color(0xFFF44336);
    final lineColor = Colors.black;

    final chartData = List.generate(cycleLength, (index) {
      final day = index + 1;
      double? bbtValue;

      for (var spot in bbtData) {
        if (spot.x.toInt() == day) {
          bbtValue = spot.y;
          break;
        }
      }

      Color color;
      if (day <= periodLength) {
        color = periodColor.withOpacity(0.7);
      } else if (day == ovulationDay) {
        color = ovulationColor;
      } else if (day >= fertileStart && day <= fertileEnd) {
        color = fertileColor;
      } else {
        color = const Color(0xFF9E9E9E);
      }

      return ChartData(
        day: day,
        bbt: bbtValue,
        color: color,
      );
    });

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 3,
          ),
        ],
      ),
      child: Column(
        children: [
          SizedBox(
            height: chartHeight,
            child: sf.SfCartesianChart(
              margin: const EdgeInsets.all(0),
              plotAreaBorderWidth: 0,
              primaryXAxis: sf.NumericAxis(
                minimum: 1,
                maximum: cycleLength.toDouble(),
                interval: 5,
                labelStyle: const TextStyle(fontSize: 10, color: Colors.black87),
                axisLine: const sf.AxisLine(width: 0),
                majorGridLines: const sf.MajorGridLines(width: 0),
                majorTickLines: const sf.MajorTickLines(size: 0),
              ),
              primaryYAxis: sf.NumericAxis(
                minimum: 36.0,
                maximum: 38.0,
                interval: 0.2,
                labelStyle: const TextStyle(fontSize: 10, color: Colors.black87),
                axisLine: const sf.AxisLine(width: 0),
                majorGridLines: const sf.MajorGridLines(
                    width: 1,
                    color: Color(0xFFF0F0F7)
                ),
                majorTickLines: const sf.MajorTickLines(size: 0),
              ),
              series: <sf.CartesianSeries>[
                sf.RangeColumnSeries<ChartData, int>(
                  dataSource: chartData,
                  xValueMapper: (ChartData data, _) => data.day,
                  lowValueMapper: (ChartData data, _) => 36.0,
                  highValueMapper: (ChartData data, _) => 38.0,
                  pointColorMapper: (ChartData data, _) => data.color.withOpacity(0.15),
                  borderWidth: 0,
                ),
                sf.LineSeries<ChartData, int>(
                  dataSource: chartData,
                  xValueMapper: (ChartData data, _) => data.day,
                  yValueMapper: (ChartData data, _) => data.bbt,
                  color: lineColor,
                  width: 3,
                  markerSettings: sf.MarkerSettings(
                    isVisible: true,
                    color: const Color(0xFFFFFFFF),
                    borderColor: lineColor,
                    borderWidth: 2,
                    shape: sf.DataMarkerType.circle,
                    height: 8,
                    width: 8,
                  ),
                ),
                if (chartData.length >= ovulationDay)
                  sf.ScatterSeries<ChartData, int>(
                    dataSource: [chartData[ovulationDay - 1]],
                    xValueMapper: (ChartData data, _) => data.day,
                    yValueMapper: (ChartData data, _) => 37.0,
                    markerSettings: sf.MarkerSettings(
                      shape: sf.DataMarkerType.diamond,
                      color: ovulationColor,
                      width: 14,
                      height: 14,
                      borderWidth: 2,
                      borderColor: Colors.white,
                    ),
                  ),
              ],
              tooltipBehavior: sf.TooltipBehavior(
                enable: true,
                format: '${translationService.translate('day')}: point.x\n${translationService.translate('temp')}: point.y°C',
              ),
            ),
          ),
          const SizedBox(height: 16),
          ChartLegend(
            periodColor: periodColor,
            fertileColor: fertileColor,
            ovulationColor: ovulationColor,
            lineColor: lineColor,
            translationService: translationService,
          ),
        ],
      ),
    );
  }
}

class ChartData {
  final int day;
  final double? bbt;
  final Color color;

  ChartData({
    required this.day,
    required this.bbt,
    required this.color,
  });
}