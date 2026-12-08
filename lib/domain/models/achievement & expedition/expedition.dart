class Expedition {
  final String id;
  final String petId;
  final String destinationId;
  final String destinationName;
  final int startHour;
  final int endHour;

  const Expedition({
    required this.id,
    required this.petId,
    required this.destinationId,
    required this.destinationName,
    required this.startHour,
    required this.endHour,
  });

  int remainingHours(int currentHour) {
    final remaining = endHour - currentHour;
    return remaining < 0 ? 0 : remaining;
  }

  Expedition copyWith({
    String? id,
    String? petId,
    String? destinationId,
    String? destinationName,
    int? startHour,
    int? endHour,
  }) {
    return Expedition(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      destinationId: destinationId ?? this.destinationId,
      destinationName: destinationName ?? this.destinationName,
      startHour: startHour ?? this.startHour,
      endHour: endHour ?? this.endHour,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'petId': petId,
      'destinationId': destinationId,
      'destinationName': destinationName,
      'startHour': startHour,
      'endHour': endHour,
    };
  }

  factory Expedition.fromJson(Map<String, dynamic> json) {
    return Expedition(
      id: json['id'] as String,
      petId: json['petId'] as String,
      destinationId: json['destinationId'] as String,
      destinationName: json['destinationName'] as String,
      startHour: json['startHour'] as int,
      endHour: json['endHour'] as int,
    );
  }

  // Alias supaya kode yang memanggil toMap/fromMap (gaya Destination) tetap jalan.
  Map<String, dynamic> toMap() => toJson();
  factory Expedition.fromMap(Map<String, dynamic> map) =>
      Expedition.fromJson(map);
}
