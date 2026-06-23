class MoveModel {
  MoveModel({
    required this.sourceIndex,
    required this.targetIndex,
    required this.pouredColors,
    required this.moveCount,
  });

  final int sourceIndex;
  final int targetIndex;
  final List<String> pouredColors;
  final int moveCount;
}
