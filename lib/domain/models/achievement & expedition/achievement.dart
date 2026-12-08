class Achievement {
  final String id;
  final String achievementName;
  final String description;
  final int rewardCoins;
  final bool isUnlocked;
  final int? unlockedHour;

  const Achievement({
    required this.id,
    required this.achievementName,
    required this.description,
    required this.rewardCoins,
    this.isUnlocked = false,
    this.unlockedHour,
  });

  Achievement copyWith({
    String? id,
    String? achievementName,
    String? description,
    int? rewardCoins,
    bool? isUnlocked,
    int? unlockedHour,
  }) {
    return Achievement(
      id: id ?? this.id,
      achievementName: achievementName ?? this.achievementName,
      description: description ?? this.description,
      rewardCoins: rewardCoins ?? this.rewardCoins,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      unlockedHour: unlockedHour ?? this.unlockedHour,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': achievementName,
      'description': description,
      'rewardCoins': rewardCoins,
      'isUnlocked': isUnlocked,
      'unlockedHour': unlockedHour,
    };
  }

  factory Achievement.fromJson(Map<String, dynamic> json) {
    return Achievement(
      id: json['id'] as String,
      achievementName: json['name'] as String,
      description: json['description'] as String,
      rewardCoins: json['rewardCoins'] as int,
      isUnlocked: json['isUnlocked'] as bool? ?? false,
      unlockedHour: json['unlockedHour'] as int?,
    );
  }
}

class AchievementIds {
  const AchievementIds._();

  static const String firstFriend = 'sahabat_pertama';
  static const String vet = 'dokter_hewan';
  static const String explorer = 'penjelajah';
  static const String bigFamily = 'keluarga_besar';
  static const String grownUp = 'tumbuh_dewasa';
  static const String tycoon = 'juragan';
}
