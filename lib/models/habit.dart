class Habit {
  final String id;
  String name;
  Set<String> daysDone;

  Habit({
    required this.id,
    required this.name,
    Set<String>? daysDone,
  }) : daysDone = daysDone ?? <String>{};

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'daysDone': daysDone.toList(),
  };

  factory Habit.fromJson(Map<String, dynamic> json) => Habit(
    id: json['id'] as String,
    name: json['name'] as String,
    daysDone: Set<String>.from(json['daysDone'] as List),
  );

  bool isDoneForDate(DateTime date) {
    final dateString = _formatDate(date);
    return daysDone.contains(dateString);
  }

  void toggleDate(DateTime date) {
    final dateString = _formatDate(date);
    if (daysDone.contains(dateString)) {
      daysDone.remove(dateString);
    } else {
      daysDone.add(dateString);
    }
  }

  bool get isDoneToday => isDoneForDate(DateTime.now());

  void toggleToday() => toggleDate(DateTime.now());

  double getWeeklySuccessRate() {
    final now = DateTime.now();
    int completedDays = 0;
    
    for (int i = 0; i < 7; i++) {
      final date = now.subtract(Duration(days: i));
      if (isDoneForDate(date)) {
        completedDays++;
      }
    }
    
    return (completedDays / 7) * 100;
  }

  static String _formatDate(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-'
           '${date.month.toString().padLeft(2, '0')}-'
           '${date.day.toString().padLeft(2, '0')}';
  }
}