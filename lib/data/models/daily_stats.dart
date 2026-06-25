class DailyStats {
  final DateTime date;
  final int intakeCalories;
  final int burnCalories;
  final int exerciseMinutes;

  DailyStats({
    required this.date,
    this.intakeCalories = 0,
    this.burnCalories = 0,
    this.exerciseMinutes = 0,
  });

  DailyStats copyWith({
    DateTime? date,
    int? intakeCalories,
    int? burnCalories,
    int? exerciseMinutes,
  }) {
    return DailyStats(
      date: date ?? this.date,
      intakeCalories: intakeCalories ?? this.intakeCalories,
      burnCalories: burnCalories ?? this.burnCalories,
      exerciseMinutes: exerciseMinutes ?? this.exerciseMinutes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'intakeCalories': intakeCalories,
      'burnCalories': burnCalories,
      'exerciseMinutes': exerciseMinutes,
    };
  }

  factory DailyStats.fromJson(Map<String, dynamic> json) {
    return DailyStats(
      date: DateTime.parse(json['date']),
      intakeCalories: json['intakeCalories'] ?? 0,
      burnCalories: json['burnCalories'] ?? 0,
      exerciseMinutes: json['exerciseMinutes'] ?? 0,
    );
  }
}
