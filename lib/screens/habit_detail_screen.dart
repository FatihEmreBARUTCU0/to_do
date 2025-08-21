import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../app.dart';
import '../models/habit.dart';
import '../l10n/strings.dart';
import '../widgets/day_cell.dart';

class HabitDetailScreen extends StatelessWidget {
  final AppState appState;
  final Habit habit;

  const HabitDetailScreen({
    super.key,
    required this.appState,
    required this.habit,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(habit.name),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildWeeklyChart(context),
            const SizedBox(height: 32),
            _buildSevenDayView(context),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyChart(BuildContext context) {
    final successRate = habit.getWeeklySuccessRate();
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              Strings.getText(appState.language, 'weekly_success'),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sections: [
                    PieChartSectionData(
                      value: successRate,
                      color: Theme.of(context).colorScheme.primary,
                      title: '${successRate.round()}%',
                      titleStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    PieChartSectionData(
                      value: 100 - successRate,
                      color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
                      title: '${(100 - successRate).round()}%',
                      titleStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ],
                  centerSpaceRadius: 40,
                  sectionsSpace: 2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSevenDayView(BuildContext context) {
    final now = DateTime.now();
    final dates = List.generate(7, (i) => now.subtract(Duration(days: 6 - i)));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              Strings.getText(appState.language, 'last_7_days'),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: dates.map((date) {
                return Expanded(
                  child: DayCell(
                    date: date,
                    isDone: habit.isDoneForDate(date),
                    isToday: _isSameDay(date, now),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}