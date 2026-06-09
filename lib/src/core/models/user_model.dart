class UserModel {
  final int id;
  final String email;
  final String name;
  final int? age;
  final String? sex;
  final double? weight;
  final double? height;
  final String? activityLevel;
  final String? goal;
  final List<String> restrictions;
  final double? dailyCalories;
  final double? proteinTarget;
  final double? carbsTarget;
  final double? fatTarget;
  final bool profileComplete;

  const UserModel({
    required this.id,
    required this.email,
    required this.name,
    this.age,
    this.sex,
    this.weight,
    this.height,
    this.activityLevel,
    this.goal,
    this.restrictions = const [],
    this.dailyCalories,
    this.proteinTarget,
    this.carbsTarget,
    this.fatTarget,
    this.profileComplete = false,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    List<String> parseRestrictions(dynamic raw) {
      if (raw == null) return [];
      if (raw is List) return raw.cast<String>();
      if (raw is String) {
        try {
          final list = (raw.replaceAll("'", '"'));
          // simple JSON parse
          return list
              .replaceAll('[', '')
              .replaceAll(']', '')
              .split(',')
              .map((e) => e.trim().replaceAll('"', ''))
              .where((e) => e.isNotEmpty)
              .toList();
        } catch (_) {
          return [];
        }
      }
      return [];
    }

    return UserModel(
      id: json['id'] as int,
      email: json['email'] as String,
      name: json['name'] as String,
      age: json['age'] as int?,
      sex: json['sex'] as String?,
      weight: (json['weight'] as num?)?.toDouble(),
      height: (json['height'] as num?)?.toDouble(),
      activityLevel: json['activity_level'] as String?,
      goal: json['goal'] as String?,
      restrictions: parseRestrictions(json['restrictions']),
      dailyCalories: (json['daily_calories'] as num?)?.toDouble(),
      proteinTarget: (json['protein_target'] as num?)?.toDouble(),
      carbsTarget: (json['carbs_target'] as num?)?.toDouble(),
      fatTarget: (json['fat_target'] as num?)?.toDouble(),
      profileComplete: json['profile_complete'] as bool? ?? false,
    );
  }

  UserModel copyWith({
    String? name,
    int? age,
    String? sex,
    double? weight,
    double? height,
    String? activityLevel,
    String? goal,
    List<String>? restrictions,
    double? dailyCalories,
    double? proteinTarget,
    double? carbsTarget,
    double? fatTarget,
    bool? profileComplete,
  }) {
    return UserModel(
      id: id,
      email: email,
      name: name ?? this.name,
      age: age ?? this.age,
      sex: sex ?? this.sex,
      weight: weight ?? this.weight,
      height: height ?? this.height,
      activityLevel: activityLevel ?? this.activityLevel,
      goal: goal ?? this.goal,
      restrictions: restrictions ?? this.restrictions,
      dailyCalories: dailyCalories ?? this.dailyCalories,
      proteinTarget: proteinTarget ?? this.proteinTarget,
      carbsTarget: carbsTarget ?? this.carbsTarget,
      fatTarget: fatTarget ?? this.fatTarget,
      profileComplete: profileComplete ?? this.profileComplete,
    );
  }
}
