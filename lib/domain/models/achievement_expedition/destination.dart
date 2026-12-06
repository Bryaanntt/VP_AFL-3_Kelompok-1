class Destination {
  final String id;
  final String destinationname;
  final int hours;
  final int minEnergy;
  final int energyCost;
  final String minStage;
  final int coinMin;
  final int coinMax;

  const Destination({
    required this.id,
    required this.destinationname,
    required this.hours,
    required this.minEnergy,
    required this.energyCost,
    required this.minStage,
    required this.coinMin,
    required this.coinMax,
  });

  factory Destination.fromMap(Map<String, dynamic> map) {
    return Destination(
      id: map['id'] as String,
      destinationname: map['name'] as String,
      hours: map['hours'] as int,
      minEnergy: map['minEnergy'] as int,
      energyCost: map['energyCost'] as int,
      minStage: map['minStage'] as String,
      coinMin: map['coinMin'] as int,
      coinMax: map['coinMax'] as int,
    );
  }

  Destination copyWith({
    String? id,
    String? destinationname,
    int? hours,
    int? minEnergy,
    int? energyCost,
    String? minStage,
    int? coinMin,
    int? coinMax,
  }) {
    return Destination(
      id: id ?? this.id,
      destinationname: destinationname ?? this.destinationname,
      hours: hours ?? this.hours,
      minEnergy: minEnergy ?? this.minEnergy,
      energyCost: energyCost ?? this.energyCost,
      minStage: minStage ?? this.minStage,
      coinMin: coinMin ?? this.coinMin,
      coinMax: coinMax ?? this.coinMax,
    );
  }
}