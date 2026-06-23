class LevelModel {
  LevelModel({
    required this.id,
    required this.difficulty,
    required this.capacity,
    required List<List<String>> tubes,
  }) : tubes = tubes.map((t) => List<String>.from(t)).toList();

  final int id;
  final String difficulty;
  final int capacity;
  final List<List<String>> tubes;

  factory LevelModel.fromJson(Map<String, dynamic> json) {
    return LevelModel(
      id: json['id'] as int,
      difficulty: json['difficulty'] as String? ?? 'easy',
      capacity: json['capacity'] as int? ?? 4,
      tubes: (json['tubes'] as List)
          .map((t) => List<String>.from(t as List))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'difficulty': difficulty,
        'capacity': capacity,
        'tubes': tubes,
      };
}
