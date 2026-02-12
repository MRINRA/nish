import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:nish/database/app_database.dart';
import 'package:intl/intl.dart';

class NutritionCharts extends StatelessWidget {
  final List<FoodEntry> weeklyFood;
  final List<WaterEntry> weeklyWater;
  final List<DailyCheckin> weeklyCheckins;

  const NutritionCharts({
    super.key,
    required this.weeklyFood,
    required this.weeklyWater,
    required this.weeklyCheckins,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Text(
            'Weekly Progress',
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        _buildProteinChart(context),
        const SizedBox(height: 24),
        _buildWaterChart(context),
        const SizedBox(height: 24),
        _buildRoutineChart(context),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildProteinChart(BuildContext context) {
    final Map<String, double> data = _getWeeklyProteinData();
    final List<String> days = data.keys.toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Protein Consistency (g)'),
              Text(
                'Avg: ${_calcAvg(data.values).toStringAsFixed(1)}g',
                style: const TextStyle(color: Colors.blueAccent),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 120,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: 200,
                barGroups: List.generate(days.length, (i) {
                  return BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: data[days[i]]!,
                        color: Colors.blueAccent,
                        width: 12,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(4),
                        ),
                      ),
                    ],
                  );
                }),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        int index = value.toInt();
                        if (index < 0 || index >= days.length) {
                          return const Text('');
                        }
                        return Text(days[index].substring(0, 1));
                      },
                    ),
                  ),
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWaterChart(BuildContext context) {
    final Map<String, double> data = _getWeeklyWaterData();
    final List<String> days = data.keys.toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Water Intake (ml)'),
              Text(
                'Avg: ${_calcAvg(data.values).toStringAsFixed(0)}ml',
                style: const TextStyle(color: Colors.cyanAccent),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 120,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: 4000,
                barGroups: List.generate(days.length, (i) {
                  return BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: data[days[i]]!,
                        color: Colors.cyanAccent,
                        width: 12,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(4),
                        ),
                      ),
                    ],
                  );
                }),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        int index = value.toInt();
                        if (index < 0 || index >= days.length) {
                          return const Text('');
                        }
                        return Text(days[index].substring(0, 1));
                      },
                    ),
                  ),
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRoutineChart(BuildContext context) {
    final Map<String, double> data = _getWeeklyRoutineData();
    final List<String> days = data.keys.toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Routine Adherence (%)'),
              Text(
                'Avg: ${_calcAvg(data.values).toStringAsFixed(0)}%',
                style: const TextStyle(color: Colors.redAccent),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 120,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: LineChart(
              LineChartData(
                minY: 0,
                maxY: 100,
                lineBarsData: [
                  LineChartBarData(
                    spots: List.generate(days.length, (i) {
                      return FlSpot(i.toDouble(), data[days[i]]!);
                    }),
                    isCurved: true,
                    color: Colors.redAccent,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: true),
                    belowBarData: BarAreaData(
                      show: true,
                      color: Colors.redAccent.withAlpha(20),
                    ),
                  ),
                ],
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        int index = value.toInt();
                        if (index < 0 || index >= days.length) {
                          return const Text('');
                        }
                        return Text(days[index].substring(0, 1));
                      },
                    ),
                  ),
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                gridData: const FlGridData(show: true, drawVerticalLine: false),
                borderData: FlBorderData(show: false),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Map<String, double> _getWeeklyProteinData() {
    final result = <String, double>{};
    final now = DateTime.now();
    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final dayKey = DateFormat('E').format(date);

      double protein = 0;
      for (final entry in weeklyFood) {
        if (entry.entryTime.year == date.year &&
            entry.entryTime.month == date.month &&
            entry.entryTime.day == date.day) {
          protein += entry.proteinG;
        }
      }
      result[dayKey] = protein;
    }
    return result;
  }

  Map<String, double> _getWeeklyWaterData() {
    final result = <String, double>{};
    final now = DateTime.now();
    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final dayKey = DateFormat('E').format(date);

      double water = 0;
      for (final entry in weeklyWater) {
        if (entry.entryTime.year == date.year &&
            entry.entryTime.month == date.month &&
            entry.entryTime.day == date.day) {
          water += entry.ml;
        }
      }
      result[dayKey] = water;
    }
    return result;
  }

  Map<String, double> _getWeeklyRoutineData() {
    final result = <String, double>{};
    final now = DateTime.now();
    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final dayKey = DateFormat('E').format(date);

      double score = 0;
      for (final checkin in weeklyCheckins) {
        if (checkin.date.year == date.year &&
            checkin.date.month == date.month &&
            checkin.date.day == date.day) {
          score = (checkin.routineFollowedScore ?? 0).toDouble();
          break;
        }
      }
      result[dayKey] = score;
    }
    return result;
  }

  double _calcAvg(Iterable<double> values) {
    if (values.isEmpty) return 0;
    return values.reduce((a, b) => a + b) / values.length;
  }
}
