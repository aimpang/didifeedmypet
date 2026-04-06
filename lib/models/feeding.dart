class Feeding {
  final String id;
  final String petId;
  final DateTime timestamp;

  Feeding({
    required this.id,
    required this.petId,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'petId': petId,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory Feeding.fromJson(Map<String, dynamic> json) {
    return Feeding(
      id: json['id'],
      petId: json['petId'],
      timestamp: DateTime.parse(json['timestamp']),
    );
  }
}
