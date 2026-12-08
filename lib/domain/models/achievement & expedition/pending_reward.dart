class PendingReward {
  final String id;
  final String destinationId;
  final String destinationName;
  final int completedHour;

  const PendingReward({
    required this.id,
    required this.destinationId,
    required this.destinationName,
    required this.completedHour,
  });

  PendingReward copyWith({
    String? id,
    String? destinationId,
    String? destinationName,
    int? completedHour,
  }) {
    return PendingReward(
      id: id ?? this.id,
      destinationId: destinationId ?? this.destinationId,
      destinationName: destinationName ?? this.destinationName,
      completedHour: completedHour ?? this.completedHour,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'destinationId': destinationId,
      'destinationName': destinationName,
      'completedHour': completedHour,
    };
  }

  factory PendingReward.fromJson(Map<String, dynamic> json) {
    return PendingReward(
      id: json['id'] as String,
      destinationId: json['destinationId'] as String,
      destinationName: json['destinationName'] as String,
      completedHour: json['completedHour'] as int,
    );
  }
}
