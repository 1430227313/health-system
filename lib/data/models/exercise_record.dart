enum ExerciseType {
  running,
  swimming,
  fitness,
  cycling,
  yoga,
  other,
}

enum ExerciseIntensity {
  low,
  medium,
  high,
}

class ExerciseRecord {
  final String id;
  final ExerciseType type;
  final int duration; // in minutes
  final ExerciseIntensity intensity;
  final int calories;
  final DateTime timestamp;

  ExerciseRecord({
    required this.id,
    required this.type,
    required this.duration,
    required this.intensity,
    required this.calories,
    required this.timestamp,
  });

  String get typeName {
    switch (type) {
      case ExerciseType.running:
        return '跑步';
      case ExerciseType.swimming:
        return '游泳';
      case ExerciseType.fitness:
        return '健身';
      case ExerciseType.cycling:
        return '骑行';
      case ExerciseType.yoga:
        return '瑜伽';
      case ExerciseType.other:
        return '其他';
    }
  }

  String get typeIcon {
    switch (type) {
      case ExerciseType.running:
        return '🏃';
      case ExerciseType.swimming:
        return '🏊';
      case ExerciseType.fitness:
        return '🏋️';
      case ExerciseType.cycling:
        return '🚴';
      case ExerciseType.yoga:
        return '🧘';
      case ExerciseType.other:
        return '⚡';
    }
  }

  String get intensityName {
    switch (intensity) {
      case ExerciseIntensity.low:
        return '低';
      case ExerciseIntensity.medium:
        return '中';
      case ExerciseIntensity.high:
        return '高';
    }
  }

  ExerciseRecord copyWith({
    String? id,
    ExerciseType? type,
    int? duration,
    ExerciseIntensity? intensity,
    int? calories,
    DateTime? timestamp,
  }) {
    return ExerciseRecord(
      id: id ?? this.id,
      type: type ?? this.type,
      duration: duration ?? this.duration,
      intensity: intensity ?? this.intensity,
      calories: calories ?? this.calories,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.index,
      'duration': duration,
      'intensity': intensity.index,
      'calories': calories,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory ExerciseRecord.fromJson(Map<String, dynamic> json) {
    return ExerciseRecord(
      id: json['id'],
      type: ExerciseType.values[json['type']],
      duration: json['duration'],
      intensity: ExerciseIntensity.values[json['intensity']],
      calories: json['calories'],
      timestamp: DateTime.parse(json['timestamp']),
    );
  }
}
