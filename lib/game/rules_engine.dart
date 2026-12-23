import '../models/board.dart';
import '../models/move.dart';
import '../models/piece.dart';
import '../models/position.dart';

class RulesEngine {
  static const _dirs = [
    [-1, -1],
    [-1, 1],
    [1, -1],
    [1, 1],
  ];

  static bool isPromotionRow(PieceColor color, int row) {
    return (color == PieceColor.white && row == 0) ||
        (color == PieceColor.black && row == 7);
  }

  static List<Move> legalMoves(Board board, PieceColor color) {
    final captures = <Move>[];
    final simples = <Move>[];
    for (final pos in board.positions()) {
      final piece = board.pieceAt(pos);
      if (piece == null || piece.color != color) continue;
      final pieceCaptures = _capturesForPiece(board, pos, piece);
      if (pieceCaptures.isNotEmpty) {
        captures.addAll(pieceCaptures);
      } else {
        simples.addAll(_simpleMovesForPiece(board, pos, piece));
      }
    }
    if (captures.isNotEmpty) {
      final maxLen =
          captures.map((m) => m.captures.length).reduce((a, b) => a > b ? a : b);
      return captures.where((m) => m.captures.length == maxLen).toList();
    }
    return simples;
  }

  static List<Move> legalMovesFrom(Board board, Position from) {
    final piece = board.pieceAt(from);
    if (piece == null) return [];
    final all = legalMoves(board, piece.color);
    return all.where((m) => m.from == from).toList();
  }

  static List<Move> _simpleMovesForPiece(
      Board board, Position pos, Piece piece) {
    final result = <Move>[];
    final dirs = _moveDirs(piece);
    for (final d in dirs) {
      final to = pos.offset(d[0], d[1]);
      if (!to.isOnBoard) continue;
      if (board.pieceAt(to) != null) continue;
      final promotes = !piece.isKing && isPromotionRow(piece.color, to.row);
      result.add(Move(from: pos, to: to, promotes: promotes));
    }
    return result;
  }

  static List<List<int>> _moveDirs(Piece piece) {
    if (piece.isKing) return _dirs;
    return piece.color == PieceColor.white
        ? const [
            [-1, -1],
            [-1, 1]
          ]
        : const [
            [1, -1],
            [1, 1]
          ];
  }

  static List<Move> _capturesForPiece(Board board, Position pos, Piece piece) {
    final result = <Move>[];
    _searchCaptures(board, pos, piece, pos, [], <Position>{}, result);
    return result;
  }

  static void _searchCaptures(
    Board board,
    Position origin,
    Piece piece,
    Position current,
    List<Position> captured,
    Set<Position> capturedSet,
    List<Move> out,
  ) {
    var found = false;
    final dirs = _moveDirs(piece);
    for (final d in dirs) {
      final mid = current.offset(d[0], d[1]);
      final landing = current.offset(d[0] * 2, d[1] * 2);
      if (!mid.isOnBoard || !landing.isOnBoard) continue;
      final midPiece = board.pieceAt(mid);
      if (midPiece == null || midPiece.color == piece.color) continue;
      if (capturedSet.contains(mid)) continue;
      final landingPiece = board.pieceAt(landing);
      if (landingPiece != null && landing != origin) continue;
      if (landing == origin && landingPiece != null) continue;

      found = true;
      final nextCaptured = [...captured, mid];
      final nextSet = <Position>{...capturedSet, mid};

      final moving = board.pieceAt(current) ?? piece;
      board.setPiece(current, null);
      final removed = board.pieceAt(mid);
      board.setPiece(mid, null);
      final promotedNow =
          !moving.isKing && isPromotionRow(moving.color, landing.row);
      final landingPiecePlaced = promotedNow ? moving.promote() : moving;
      board.setPiece(landing, landingPiecePlaced);

      if (promotedNow) {
        out.add(Move(
            from: origin,
            to: landing,
            captures: nextCaptured,
            promotes: true));
      } else {
        final before = out.length;
        _searchCaptures(board, origin, landingPiecePlaced, landing,
            nextCaptured, nextSet, out);
        if (out.length == before) {
          out.add(Move(
              from: origin,
              to: landing,
              captures: nextCaptured,
              promotes: false));
        }
      }

      board.setPiece(landing, null);
      board.setPiece(mid, removed);
      board.setPiece(current, moving);
    }
    if (!found && captured.isNotEmpty) {
      final moving = board.pieceAt(current) ?? piece;
      final promotes = !moving.isKing && isPromotionRow(moving.color, current.row);
      out.add(Move(
          from: origin,
          to: current,
          captures: List<Position>.from(captured),
          promotes: promotes));
    }
  }

  static Board applyMove(Board board, Move move) {
    final next = board.copy();
    final piece = next.pieceAt(move.from);
    if (piece == null) return next;
    next.setPiece(move.from, null);
    for (final cap in move.captures) {
      next.setPiece(cap, null);
    }
    var placed = piece;
    if (move.promotes && !piece.isKing) {
      placed = piece.promote();
    } else if (!piece.isKing && isPromotionRow(piece.color, move.to.row)) {
      placed = piece.promote();
    }
    next.setPiece(move.to, placed);
    return next;
  }

  static PieceColor opponent(PieceColor c) =>
      c == PieceColor.white ? PieceColor.black : PieceColor.white;

  static bool hasMoves(Board board, PieceColor color) =>
      legalMoves(board, color).isNotEmpty;

  static PieceColor? winner(Board board) {
    final whiteMoves = hasMoves(board, PieceColor.white);
    final blackMoves = hasMoves(board, PieceColor.black);
    final whiteCount = board.count(PieceColor.white);
    final blackCount = board.count(PieceColor.black);
    if (whiteCount == 0 || !whiteMoves) {
      return (blackCount > 0 || blackMoves) ? PieceColor.black : null;
    }
    if (blackCount == 0 || !blackMoves) {
      return (whiteCount > 0 || whiteMoves) ? PieceColor.white : null;
    }
    return null;
  }
}
