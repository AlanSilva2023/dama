import 'piece.dart';
import 'position.dart';

class Board {
  static const int size = 8;
  final List<List<Piece?>> cells;

  Board(this.cells);

  factory Board.initial() {
    final cells = List.generate(size, (_) => List<Piece?>.filled(size, null));
    for (var row = 0; row < size; row++) {
      for (var col = 0; col < size; col++) {
        if ((row + col) % 2 == 1) {
          if (row < 3) {
            cells[row][col] = const Piece(color: PieceColor.black, type: PieceType.man);
          } else if (row > 4) {
            cells[row][col] = const Piece(color: PieceColor.white, type: PieceType.man);
          }
        }
      }
    }
    return Board(cells);
  }

  Piece? pieceAt(Position p) {
    if (!p.isOnBoard) return null;
    return cells[p.row][p.col];
  }

  void setPiece(Position p, Piece? piece) {
    cells[p.row][p.col] = piece;
  }

  Board copy() {
    return Board(List.generate(size, (r) => List<Piece?>.from(cells[r])));
  }

  Iterable<Position> positions() sync* {
    for (var r = 0; r < size; r++) {
      for (var c = 0; c < size; c++) {
        yield Position(r, c);
      }
    }
  }

  int count(PieceColor color) {
    var n = 0;
    for (final p in positions()) {
      final piece = pieceAt(p);
      if (piece != null && piece.color == color) n++;
    }
    return n;
  }
}
