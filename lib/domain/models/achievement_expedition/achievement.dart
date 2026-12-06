class Achievement {
  final String id;
  final String achivementname;
  final String description;
  final int rewardCoins;
  final bool isUnlocked;
  final int? unlockedHour;

  const Achievement({
    required this.id,
    required this.achivementname,
    required this.description,
    required this.rewardCoins,
    this.isUnlocked = false,
    this.unlockedHour,
  });

  Achievement copyWith({
    String? id,
    String? achivementname,
    String? description,
    int? rewardCoins,
    bool? isUnlocked,
    int? unlockedHour,
  }) {
    return Achievement(
      id: id ?? this.id,
      achivementname: achivementname ?? this.achivementname,
      description: description ?? this.description,
      rewardCoins: rewardCoins ?? this.rewardCoins,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      unlockedHour: unlockedHour ?? this.unlockedHour,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': achivementname,
      'description': description,
      'rewardCoins': rewardCoins,
      'isUnlocked': isUnlocked,
      'unlockedHour': unlockedHour,
    };
  }

  factory Achievement.fromJson(Map<String, dynamic> json) {
    return Achievement(
      id: json['id'] as String,
      achivementname: json['name'] as String,
      description: json['description'] as String,
      rewardCoins: json['rewardCoins'] as int,
      isUnlocked: json['isUnlocked'] as bool? ?? false,
      unlockedHour: json['unlockedHour'] as int?,
    );
  }
}