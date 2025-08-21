import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../app.dart';
import '../models/habit.dart';
import '../data/habit_repository.dart';
import '../services/notifications.dart';
import '../l10n/strings.dart';

class SettingsScreen extends StatefulWidget {
  final AppState appState;
  final List<Habit> habits;
  final VoidCallback onHabitsChanged;

  const SettingsScreen({
    super.key,
    required this.appState,
    required this.habits,
    required this.onHabitsChanged,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late HabitRepository _repository;

  @override
  void initState() {
    super.initState();
    _repository = HabitRepository(widget.appState.prefs);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(Strings.getText(widget.appState.language, 'settings')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildThemeSection(),
          const SizedBox(height: 16),
          _buildLanguageSection(),
          const SizedBox(height: 16),
          _buildDataSection(),
          const SizedBox(height: 16),
          _buildNotificationSection(),
        ],
      ),
    );
  }

  Widget _buildThemeSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              Strings.getText(widget.appState.language, 'theme'),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment(
                  value: ThemeMode.light,
                  label: Text(Strings.getText(widget.appState.language, 'light')),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  label: Text(Strings.getText(widget.appState.language, 'dark')),
                ),
                ButtonSegment(
                  value: ThemeMode.system,
                  label: Text(Strings.getText(widget.appState.language, 'system')),
                ),
              ],
              selected: {widget.appState.themeMode},
              onSelectionChanged: (Set<ThemeMode> selection) {
                widget.appState.setThemeMode(selection.first);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              Strings.getText(widget.appState.language, 'language'),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            SegmentedButton<String>(
              segments: [
                ButtonSegment(
                  value: 'en',
                  label: Text(Strings.getText(widget.appState.language, 'english')),
                ),
                ButtonSegment(
                  value: 'tr',
                  label: Text(Strings.getText(widget.appState.language, 'turkish')),
                ),
              ],
              selected: {widget.appState.language},
              onSelectionChanged: (Set<String> selection) {
                widget.appState.setLanguage(selection.first);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Data Management',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _exportData,
                    child: Text(Strings.getText(widget.appState.language, 'export_data')),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _importData,
                    child: Text(Strings.getText(widget.appState.language, 'import_data')),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Notifications',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _testNotification,
                child: Text(Strings.getText(widget.appState.language, 'test_notification')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _exportData() async {
    final jsonData = _repository.exportToJson(widget.habits);
    await Clipboard.setData(ClipboardData(text: jsonData));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(Strings.getText(widget.appState.language, 'data_exported')),
        ),
      );
    }
  }

  Future<void> _importData() async {
    final TextEditingController controller = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(Strings.getText(widget.appState.language, 'import_data_title')),
        content: TextField(
          controller: controller,
          maxLines: 5,
          decoration: InputDecoration(
            hintText: Strings.getText(widget.appState.language, 'paste_json'),
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(Strings.getText(widget.appState.language, 'cancel')),
          ),
          ElevatedButton(
            onPressed: () => _performImport(controller.text),
            child: Text(Strings.getText(widget.appState.language, 'import')),
          ),
        ],
      ),
    );
  }

  Future<void> _performImport(String jsonData) async {
    try {
      final habits = _repository.importFromJson(jsonData);
      await _repository.saveHabits(habits);
      widget.onHabitsChanged();
      
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(Strings.getText(widget.appState.language, 'data_imported')),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(Strings.getText(widget.appState.language, 'invalid_json')),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  Future<void> _testNotification() async {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(Strings.getText(widget.appState.language, 'test_notification_sent')),
      ),
    );
    await NotificationService.showTestNotification();
  }
}