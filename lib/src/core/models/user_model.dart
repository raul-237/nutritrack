class UserModel {
  final String id; // Firebase UID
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

  factory UserModel.fromFirestore(String uid, Map<String, dynamic> data) {
    return UserModel(
      id:             uid,
      email:          data['email'] as String? ?? '',
      name:           data['name']  as String? ?? '',
      age:            data['age']   as int?,
      sex:            data['sex']   as String?,
      weight:         (data['weight']  as num?)?.toDouble(),
      height:         (data['height']  as num?)?.toDouble(),
      activityLevel:  data['activity_level'] as String?,
      goal:           data['goal']           as String?,
      restrictions:   (data['restrictions'] as List?)?.cast<String>() ?? [],
      dailyCalories:  (data['daily_calories']  as num?)?.toDouble(),
      proteinTarget:  (data['protein_target']  as num?)?.toDouble(),
      carbsTarget:    (data['carbs_target']    as num?)?.toDouble(),
      fatTarget:      (data['fat_target']      as num?)?.toDouble(),
      profileComplete: data['profile_complete'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toFirestore() => {
    'email':            email,
    'name':             name,
    if (age != null)           'age':            age,
    if (sex != null)           'sex':            sex,
    if (weight != null)        'weight':         weight,
    if (height != null)        'height':         height,
    if (activityLevel != null) 'activity_level': activityLevel,
    if (goal != null)          'goal':           goal,
    'restrictions':     restrictions,
    if (dailyCalories != null) 'daily_calories': dailyCalories,
    if (proteinTarget != null) 'protein_target': proteinTarget,
    if (carbsTarget != null)   'carbs_target':   carbsTarget,
    if (fatTarget != null)     'fat_target':     fatTarget,
    'profile_complete': profileComplete,
  };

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
      id:             id,
      email:          email,
      name:           name           ?? this.name,
      age:            age            ?? this.age,
      sex:            sex            ?? this.sex,
      weight:         weight         ?? this.weight,
      height:         height         ?? this.height,
      activityLevel:  activityLevel  ?? this.activityLevel,
      goal:           goal           ?? this.goal,
      restrictions:   restrictions   ?? this.restrictions,
      dailyCalories:  dailyCalories  ?? this.dailyCalories,
      proteinTarget:  proteinTarget  ?? this.proteinTarget,
      carbsTarget:    carbsTarget    ?? this.carbsTarget,
      fatTarget:      fatTarget      ?? this.fatTarget,
      profileComplete: profileComplete ?? this.profileComplete,
    );
  }
}
