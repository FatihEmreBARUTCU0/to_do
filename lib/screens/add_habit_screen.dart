import 'package:flutter/material.dart';
import '../app.dart';
import '../data/habit_repository.dart';
import '../models/habit.dart';
import '../l10n/strings.dart';

class AddHabitScreen extends StatefulWidget {
  final AppState appState;
  final HabitRepository repository;

  const AddHabitScreen({
    super.key,
    required this.appState,
    required this.repository,
  });

  @override
  State<AddHabitScreen> createState() => _AddHabitScreenState();
}

class _AddHabitScreenState extends State<AddHabitScreen> {
  final TextEditingController _nameController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _loading = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(Strings.getText(widget.appState.language, 'add_habit')),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: Strings.getText(widget.appState.language, 'habit_name'),
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return Strings.getText(widget.appState.language, 'habit_name_required');
                  }
                  return null;
                },
                autofocus: true,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _saveHabit,
                  child: _loading
                      ? const CircularProgressIndicator()
                      : Text(Strings.getText(widget.appState.language, 'save')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveHabit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _loading = true;
    });

    final habit = Habit(
      id: DateTime.now().microsecondsSinceEpoch.toRadixString(36),
      name: _nameController.text.trim(),
    );

    try {
      await widget.repository.addHabit(habit);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(Strings.getText(widget.appState.language, 'habit_added')),
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }
}