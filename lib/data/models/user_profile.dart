enum Gender { male, female }

class UserProfile {
  final String name;
  final int age;
  final Gender gender;
  final double height; // in cm
  final double weight; // in kg
  final double targetWeight; // in kg

  UserProfile({
    this.name = '',
    this.age = 0,
    this.gender = Gender.male,
    this.height = 0,
    this.weight = 0,
    this.targetWeight = 0,
  });

  double? get bmi {
    if (height <= 0 || weight <= 0) return null;
    final heightInMeters = height / 100;
    return weight / (heightInMeters * heightInMeters);
  }

  String get bmiString => bmi?.toStringAsFixed(1) ?? '--';

  UserProfile copyWith({
    String? name,
    int? age,
    Gender? gender,
    double? height,
    double? weight,
    double? targetWeight,
  }) {
    return UserProfile(
      name: name ?? this.name,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      targetWeight: targetWeight ?? this.targetWeight,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'age': age,
      'gender': gender.index,
      'height': height,
      'weight': weight,
      'targetWeight': targetWeight,
    };
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      name: json['name'] ?? '',
      age: json['age'] ?? 0,
      gender: Gender.values[json['gender'] ?? 0],
      height: (json['height'] ?? 0).toDouble(),
      weight: (json['weight'] ?? 0).toDouble(),
      targetWeight: (json['targetWeight'] ?? 0).toDouble(),
    );
  }
}
