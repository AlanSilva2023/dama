import 'package:flutter_test/flutter_test.dart';
import 'package:dama/models/board.dart';
import 'package:dama/models/piece.dart';
import 'package:dama/models/position.dart';
import 'package:dama/game/rules_engine.dart';
import 'package:dama/game/ai_player.dart';

void main() {
  test('initial board has 12 pieces per side', () {
    final board = Board.initial();
    expect(board.count(PieceColor.white), 12);
    expect(board.count(PieceColor.black), 12);
  });

  test('white has opening moves', () {
    final board = Board.initial();
    final moves = RulesEngine.legalMoves(board, PieceColor.white);
    expect(moves.isNotEmpty, true);
    expect(moves.every((m) => m.captures.isEmpty), true);
  });

  test('capture is mandatory', () {
    final board = Board.initial();
    for (final p in board.positions()) {
      board.setPiece(p, null);
    }
    board.setPiece(const Position(5, 2), const Piece(color: PieceColor.white, type: PieceType.man));
    board.setPiece(const Position(4, 3), const Piece(color: PieceColor.black, type: PieceType.man));
    board.setPiece(const Position(6, 5), const Piece(color: PieceColor.white, type: PieceType.man));
    final moves = RulesEngine.legalMoves(board, PieceColor.white);
    expect(moves.isNotEmpty, true);
    expect(moves.every((m) => m.isCapture), true);
    expect(moves.any((m) => m.to == const Position(3, 4)), true);
  });

  test('promotion happens on last row', () {
    final board = Board.initial();
    for (final p in board.positions()) {
      board.setPiece(p, null);
    }
    board.setPiece(const Position(1, 2), const Piece(color: PieceColor.white, type: PieceType.man));
    final moves = RulesEngine.legalMoves(board, PieceColor.white);
    final promo = moves.firstWhere((m) => m.to == const Position(0, 1) || m.to == const Position(0, 3));
    expect(promo.promotes, true);
    final next = RulesEngine.applyMove(board, promo);
    final placed = next.pieceAt(promo.to);
    expect(placed, isNotNull);
    expect(placed!.isKing, true);
  });

  test('ai returns a legal move', () {
    final board = Board.initial();
    final ai = AiPlayer();
    final move = ai.chooseMove(board, PieceColor.black, Difficulty.easy);
    expect(move, isNotNull);
    final legal = RulesEngine.legalMoves(board, PieceColor.black);
    final matches = legal.any((m) => m.from == move!.from && m.to == move.to);
    expect(matches, true);
  });
}
