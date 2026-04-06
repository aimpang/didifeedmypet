class Pet {
  final String id;
  final String name;
  final String type;
  final int mealsPerDay;
  final List<String> reminderTimes; // e.g. ["08:30", "18:00"]
  final DateTime createdAt;

  Pet({
    required this.id,
    required this.name,
    required this.type,
    required this.mealsPerDay,
    this.reminderTimes = const [],
    required this.createdAt,
  });

  Pet copyWith({
    String? id,
    String? name,
    String? type,
    int? mealsPerDay,
    List<String>? reminderTimes,
    DateTime? createdAt,
  }) {
    return Pet(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      mealsPerDay: mealsPerDay ?? this.mealsPerDay,
      reminderTimes: reminderTimes ?? this.reminderTimes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'mealsPerDay': mealsPerDay,
      'reminderTimes': reminderTimes,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Pet.fromJson(Map<String, dynamic> json) {
    // Backward compat: old data has 'reminderTime' as a single string
    List<String> times = [];
    if (json['reminderTimes'] is List) {
      times = List<String>.from(json['reminderTimes']);
    } else if (json['reminderTime'] is String) {
      times = [json['reminderTime'] as String];
    }

    return Pet(
      id: json['id'],
      name: json['name'],
      type: json['type'],
      mealsPerDay: json['mealsPerDay'] ?? 1,
      reminderTimes: times,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }
}
