enum PieceColor { white, black }

enum PieceType { man, king }

class Piece {
  final PieceColor color;
  final PieceType type;

  const Piece({required this.color, required this.type});

  Piece promote() => Piece(color: color, type: PieceType.king);
  bool get isKing => type == PieceType.king;
  bool get isWhite => color == PieceColor.white;
  bool get isBlack => color == PieceColor.black;

  Piece copyWith({PieceColor? color, PieceType? type}) =>
      Piece(color: color ?? this.color, type: type ?? this.type);

  @override
  String toString() => '${color.name} ${type.name}';
}
