import 'dart:math';

import '../models/board.dart';
import '../models/move.dart';
import '../models/piece.dart';
import '../models/position.dart';
import 'rules_engine.dart';

enum Difficulty { easy, medium, hard }

class AiPlayer {
  final Random _random = Random();

  int depthFor(Difficulty d) {
    switch (d) {
      case Difficulty.easy:
        return 2;
      case Difficulty.medium:
        return 4;
      case Difficulty.hard:
        return 6;
    }
  }

  Move? chooseMove(Board board, PieceColor color, Difficulty difficulty) {
    final moves = RulesEngine.legalMoves(board, color);
    if (moves.isEmpty) return null;
    if (difficulty == Difficulty.easy && _random.nextInt(100) < 35) {
      return moves[_random.nextInt(moves.length)];
    }
    final depth = depthFor(difficulty);
    Move? best;
    var bestScore = -1000000;
    final ordered = _orderMoves(board, moves, color);
    for (final move in ordered) {
      final next = RulesEngine.applyMove(board, move);
      final score = _minimax(next, depth - 1, -1000000, 1000000, false, color);
      final jitter = _random.nextInt(3);
      final total = score + jitter;
      if (total > bestScore) {
        bestScore = total;
        best = move;
      }
    }
    return best ?? moves.first;
  }

  List<Move> _orderMoves(Board board, List<Move> moves, PieceColor color) {
    final list = List<Move>.from(moves);
    list.sort((a, b) => _moveHeuristic(board, b, color).compareTo(_moveHeuristic(board, a, color)));
    return list;
  }

  int _moveHeuristic(Board board, Move move, PieceColor color) {
    var score = move.captures.length * 100;
    if (move.promotes) score += 80;
    final toRow = move.to.row;
    if (color == PieceColor.black) {
      score += toRow;
    } else {
      score += (7 - toRow);
    }
    return score;
  }

  int _minimax(Board board, int depth, int alpha, int beta, bool maximizing,
      PieceColor aiColor) {
    final winner = RulesEngine.winner(board);
    if (winner == aiColor) return 100000 + depth;
    if (winner == RulesEngine.opponent(aiColor)) return -100000 - depth;
    if (depth == 0) return _evaluate(board, aiColor);

    final color = maximizing ? aiColor : RulesEngine.opponent(aiColor);
    final moves = RulesEngine.legalMoves(board, color);
    if (moves.isEmpty) {
      return maximizing ? -100000 : 100000;
    }

    if (maximizing) {
      var value = -1000000;
      for (final move in _orderMoves(board, moves, color)) {
        final next = RulesEngine.applyMove(board, move);
        value = max(value, _minimax(next, depth - 1, alpha, beta, false, aiColor));
        alpha = max(alpha, value);
        if (alpha >= beta) break;
      }
      return value;
    } else {
      var value = 1000000;
      for (final move in _orderMoves(board, moves, color)) {
        final next = RulesEngine.applyMove(board, move);
        value = min(value, _minimax(next, depth - 1, alpha, beta, true, aiColor));
        beta = min(beta, value);
        if (alpha >= beta) break;
      }
      return value;
    }
  }

  int _evaluate(Board board, PieceColor aiColor) {
    var score = 0;
    for (final pos in board.positions()) {
      final piece = board.pieceAt(pos);
      if (piece == null) continue;
      final value = _pieceValue(piece, pos);
      score += piece.color == aiColor ? value : -value;
    }
    score += (RulesEngine.legalMoves(board, aiColor).length -
            RulesEngine.legalMoves(board, RulesEngine.opponent(aiColor)).length) *
        2;
    return score;
  }

  int _pieceValue(Piece piece, Position pos) {
    var value = piece.isKing ? 50 : 10;
    if (!piece.isKing) {
      final progress = piece.color == PieceColor.white ? (7 - pos.row) : pos.row;
      value += progress;
    }
    if (pos.col == 0 || pos.col == 7 || pos.row == 0 || pos.row == 7) {
      value += 1;
    }
    if ((pos.row == 3 || pos.row == 4) && (pos.col >= 2 && pos.col <= 5)) {
      value += 1;
    }
    return value;
  }
}
