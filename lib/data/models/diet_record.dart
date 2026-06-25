enum MealType {
  breakfast,
  lunch,
  dinner,
  snack,
}

class Nutrients {
  final int calories;
  final double protein;
  final double carbs;
  final double fat;

  Nutrients({
    this.calories = 0,
    this.protein = 0,
    this.carbs = 0,
    this.fat = 0,
  });

  Nutrients copyWith({
    int? calories,
    double? protein,
    double? carbs,
    double? fat,
  }) {
    return Nutrients(
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fat: fat ?? this.fat,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
    };
  }

  factory Nutrients.fromJson(Map<String, dynamic> json) {
    return Nutrients(
      calories: json['calories'] ?? 0,
      protein: (json['protein'] ?? 0).toDouble(),
      carbs: (json['carbs'] ?? 0).toDouble(),
      fat: (json['fat'] ?? 0).toDouble(),
    );
  }
}

class DietRecord {
  final String id;
  final MealType mealType;
  final String foodName;
  final int portion; // in grams
  final Nutrients nutrients;
  final DateTime timestamp;

  DietRecord({
    required this.id,
    required this.mealType,
    required this.foodName,
    required this.portion,
    required this.nutrients,
    required this.timestamp,
  });

  String get mealTypeName {
    switch (mealType) {
      case MealType.breakfast:
        return '早餐';
      case MealType.lunch:
        return '午餐';
      case MealType.dinner:
        return '晚餐';
      case MealType.snack:
        return '加餐';
    }
  }

  String get mealTypeIcon {
    switch (mealType) {
      case MealType.breakfast:
        return '🌅';
      case MealType.lunch:
        return '☀️';
      case MealType.dinner:
        return '🌙';
      case MealType.snack:
        return '🍪';
    }
  }

  DietRecord copyWith({
    String? id,
    MealType? mealType,
    String? foodName,
    int? portion,
    Nutrients? nutrients,
    DateTime? timestamp,
  }) {
    return DietRecord(
      id: id ?? this.id,
      mealType: mealType ?? this.mealType,
      foodName: foodName ?? this.foodName,
      portion: portion ?? this.portion,
      nutrients: nutrients ?? this.nutrients,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'mealType': mealType.index,
      'foodName': foodName,
      'portion': portion,
      'nutrients': nutrients.toJson(),
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory DietRecord.fromJson(Map<String, dynamic> json) {
    return DietRecord(
      id: json['id'],
      mealType: MealType.values[json['mealType']],
      foodName: json['foodName'],
      portion: json['portion'],
      nutrients: Nutrients.fromJson(json['nutrients']),
      timestamp: DateTime.parse(json['timestamp']),
    );
  }
}
