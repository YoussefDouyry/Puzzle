class TubeModel {
  TubeModel({required List<String> colors, required this.capacity})
      : colors = List<String>.from(colors);

  final List<String> colors;
  final int capacity;

  bool get isEmpty => colors.isEmpty;
  bool get isFull => colors.length >= capacity;
  String? get topColor => isEmpty ? null : colors.last;
  int get availableSpace => capacity - colors.length;

  TubeModel copy() => TubeModel(colors: colors, capacity: capacity);

  List<String> pourOut(int count) {
    if (count <= 0 || isEmpty) return [];
    final actual = count.clamp(0, colors.length);
    final poured = colors.sublist(colors.length - actual);
    colors.removeRange(colors.length - actual, colors.length);
    return poured;
  }

  void pourIn(List<String> blocks) {
    colors.addAll(blocks);
  }

  Map<String, dynamic> toJson() => {'colors': colors, 'capacity': capacity};

  factory TubeModel.fromJson(Map<String, dynamic> json) {
    return TubeModel(
      colors: List<String>.from(json['colors'] as List? ?? []),
      capacity: json['capacity'] as int? ?? 4,
    );
  }
}
