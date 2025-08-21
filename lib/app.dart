import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'l10n/strings.dart';
import 'theme/app_theme.dart';
import 'screens/onboarding_screen.dart';
import 'screens/habit_list_screen.dart';

class HabitTrackerApp extends StatefulWidget {
  final SharedPreferences prefs;
  
  const HabitTrackerApp({super.key, required this.prefs});

  @override
  State<HabitTrackerApp> createState() => _HabitTrackerAppState();
}

class _HabitTrackerAppState extends State<HabitTrackerApp> {
  late AppState _appState;

  @override
  void initState() {
    super.initState();
    _appState = AppState(widget.prefs);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _appState,
      builder: (context, child) {
        return MaterialApp(
          title: Strings.getText(_appState.language, 'app_title'),
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: _appState.themeMode,
          home: _appState.onboardingSeen 
              ? HabitListScreen(appState: _appState)
              : OnboardingScreen(appState: _appState),
        );
      },
    );
  }
}

class AppState extends ChangeNotifier {
  final SharedPreferences _prefs;
  
  AppState(this._prefs) {
    _loadSettings();
  }

  String _language = 'en';
  String get language => _language;

  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  bool _onboardingSeen = false;
  bool get onboardingSeen => _onboardingSeen;

  SharedPreferences get prefs => _prefs;

  void _loadSettings() {
    _language = _prefs.getString('language') ?? 'en';
    final themeString = _prefs.getString('theme') ?? 'system';
    _themeMode = ThemeMode.values.firstWhere(
      (e) => e.name == themeString,
      orElse: () => ThemeMode.system,
    );
    _onboardingSeen = _prefs.getBool('onboarding_seen') ?? false;
  }

  Future<void> setLanguage(String lang) async {
    _language = lang;
    await _prefs.setString('language', lang);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _prefs.setString('theme', mode.name);
    notifyListeners();
  }

  Future<void> setOnboardingSeen(bool seen) async {
    _onboardingSeen = seen;
    await _prefs.setBool('onboarding_seen', seen);
    notifyListeners();
  }
}