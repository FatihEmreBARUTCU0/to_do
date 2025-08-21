import 'package:flutter/material.dart';
import '../app.dart';
import '../data/habit_repository.dart';
import '../models/habit.dart';
import '../l10n/strings.dart';
import '../widgets/habit_tile.dart';
import 'add_habit_screen.dart';
import 'settings_screen.dart';

class HabitListScreen extends StatefulWidget {
  final AppState appState;

  const HabitListScreen({super.key, required this.appState});

  @override
  State<HabitListScreen> createState() => _HabitListScreenState();
}

class _HabitListScreenState extends State<HabitListScreen> {
  late HabitRepository _repository;
  List<Habit> _habits = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _repository = HabitRepository(widget.appState.prefs);
    _loadHabits();
  }

  Future<void> _loadHabits() async {
    final habits = await _repository.loadHabits();
    if (mounted) {
      setState(() {
        _habits = habits;
        _loading = false;
      });
    }
    // Save sample habits if they were created
    if (habits.isNotEmpty) {
      await _repository.saveHabits(habits);
    }
  }

  Future<void> _refreshHabits() async {
    setState(() {
      _loading = true;
    });
    await _loadHabits();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(Strings.getText(widget.appState.language, 'habits')),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => SettingsScreen(
                    appState: widget.appState,
                    habits: _habits,
                    onHabitsChanged: _refreshHabits,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: _loading ? _buildLoading() : _buildBody(),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => AddHabitScreen(
                appState: widget.appState,
                repository: _repository,
              ),
            ),
          ).then((_) => _refreshHabits());
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildLoading() {
    return const Center(
      child: CircularProgressIndicator(),
    );
  }

  Widget _buildBody() {
    if (_habits.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: _refreshHabits,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _habits.length,
        itemBuilder: (context, index) {
          return HabitTile(
            habit: _habits[index],
            appState: widget.appState,
            repository: _repository,
            onChanged: _refreshHabits,
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.track_changes,
              size: 80,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 24),
            Text(
              Strings.getText(widget.appState.language, 'empty_habits'),
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}