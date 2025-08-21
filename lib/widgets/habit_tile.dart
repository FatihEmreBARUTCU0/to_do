import 'package:flutter/material.dart';
import '../app.dart';
import '../data/habit_repository.dart';
import '../models/habit.dart';
import '../l10n/strings.dart';
import '../screens/edit_habit_screen.dart';
import '../screens/habit_detail_screen.dart';

class HabitTile extends StatelessWidget {
  final Habit habit;
  final AppState appState;
  final HabitRepository repository;
  final VoidCallback onChanged;

  const HabitTile({
    super.key,
    required this.habit,
    required this.appState,
    required this.repository,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => HabitDetailScreen(
                        appState: appState,
                        habit: habit,
                      ),
                    ),
                  );
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${habit.getWeeklySuccessRate().round()}% ${Strings.getText(appState.language, 'weekly_success').toLowerCase()}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(
                    habit.isDoneToday ? Icons.check_circle : Icons.circle_outlined,
                    color: habit.isDoneToday 
                        ? Theme.of(context).colorScheme.primary 
                        : Theme.of(context).colorScheme.outline,
                  ),
                  onPressed: () => _toggleToday(context),
                  tooltip: Strings.getText(appState.language, 'today'),
                ),
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () => _editHabit(context),
                  tooltip: Strings.getText(appState.language, 'edit_habit'),
                ),
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => _deleteHabit(context),
                  tooltip: Strings.getText(appState.language, 'delete'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _toggleToday(BuildContext context) async {
    habit.toggleToday();
    await repository.updateHabit(habit);
    onChanged();
  }

  void _editHabit(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => EditHabitScreen(
          appState: appState,
          repository: repository,
          habit: habit,
        ),
      ),
    ).then((_) => onChanged());
  }

  Future<void> _deleteHabit(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(Strings.getText(appState.language, 'delete')),
        content: Text(Strings.getText(appState.language, 'delete_habit_confirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(Strings.getText(appState.language, 'cancel')),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            child: Text(Strings.getText(appState.language, 'delete')),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await repository.deleteHabit(habit.id);
      onChanged();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(Strings.getText(appState.language, 'habit_deleted')),
          ),
        );
      }
    }
  }
}