import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import 'ai_player.dart';

import '../models/board.dart';
import '../models/move.dart';
import '../models/piece.dart';
import '../models/position.dart';
import 'rules_engine.dart';

enum GameStatus { playing, playerWon, aiWon, draw }

class _AiRequest {
  final Board board;
  final PieceColor color;
  final Difficulty difficulty;
  _AiRequest(this.board, this.color, this.difficulty);
}

Move? _aiCompute(_AiRequest req) {
  final ai = AiPlayer();
  return ai.chooseMove(req.board, req.color, req.difficulty);
}

class GameController extends ChangeNotifier {
  Board board = Board.initial();
  final PieceColor playerColor = PieceColor.white;
  PieceColor turn = PieceColor.white;
  Position? selected;
  List<Move> legalMoves = [];
  Move? lastMove;
  GameStatus status = GameStatus.playing;
  Difficulty difficulty = Difficulty.medium;
  bool aiThinking = false;
  String statusMessage = 'Sua vez. Selecione uma peça branca.';

  PieceColor get aiColor => RulesEngine.opponent(playerColor);

  void newGame({Difficulty? difficulty}) {
    if (difficulty != null) this.difficulty = difficulty;
    board = Board.initial();
    turn = PieceColor.white;
    selected = null;
    legalMoves = [];
    lastMove = null;
    status = GameStatus.playing;
    aiThinking = false;
    statusMessage = 'Novo jogo. Sua vez. Selecione uma peça branca.';
    notifyListeners();
    _announce(statusMessage);
  }

  void setDifficulty(Difficulty d) {
    difficulty = d;
    notifyListeners();
    _announce('Dificuldade: ${difficultyLabel(d)}.');
  }

  static String difficultyLabel(Difficulty d) {
    switch (d) {
      case Difficulty.easy:
        return 'Fácil';
      case Difficulty.medium:
        return 'Médio';
      case Difficulty.hard:
        return 'Difícil';
    }
  }

  List<Move> movesFrom(Position pos) =>
      legalMoves.where((m) => m.from == pos).toList();

  bool isLegalDestination(Position pos) =>
      selected != null && legalMoves.any((m) => m.to == pos);

  bool isCapturePosition(Position pos) =>
      legalMoves.any((m) => m.captures.contains(pos));

  void select(Position pos) {
    if (status != GameStatus.playing || aiThinking) return;
    if (turn != playerColor) return;
    final piece = board.pieceAt(pos);
    if (piece == null) {
      if (selected != null && isLegalDestination(pos)) {
        _playPlayerMove(pos);
      } else {
        _announce('Casa vazia.');
      }
      return;
    }
    if (piece.color != playerColor) {
      _announce('Essa peça é do computador.');
      return;
    }
    final moves = RulesEngine.legalMovesFrom(board, pos);
    final allMoves = RulesEngine.legalMoves(board, playerColor);
    final mustCapture = allMoves.any((m) => m.isCapture);
    if (moves.isEmpty) {
      if (mustCapture) {
        _announce('Captura obrigatória. Selecione uma peça que possa capturar.');
      } else {
        _announce('Essa peça não tem movimentos.');
      }
      return;
    }
    selected = pos;
    legalMoves = moves;
    final captureNote = moves.first.isCapture ? ' Captura obrigatória.' : '';
    statusMessage =
        'Peça selecionada em ${posLabel(pos)}. ${moves.length} movimento(s) possível(is).$captureNote';
    notifyListeners();
    _announce(statusMessage);
  }

  void _playPlayerMove(Position to) {
    final options = legalMoves.where((m) => m.to == to).toList();
    if (options.isEmpty) {
      _announce('Movimento inválido.');
      return;
    }
    options.sort((a, b) => b.captures.length.compareTo(a.captures.length));
    final move = options.first;
    _applyAndAnnounce(move, playerColor);
    selected = null;
    legalMoves = [];
    notifyListeners();
    _afterMove();
  }

  void _applyAndAnnounce(Move move, PieceColor who) {
    board = RulesEngine.applyMove(board, move);
    lastMove = move;
    final whoLabel = who == playerColor ? 'Você' : 'Computador';
    final captureText = move.captures.isEmpty
        ? ''
        : move.captures.length == 1
            ? ' Capturou 1 peça.'
            : ' Capturou ${move.captures.length} peças.';
    final promoText = move.promotes ? ' Virou dama.' : '';
    statusMessage =
        '$whoLabel moveu de ${posLabel(move.from)} para ${posLabel(move.to)}.$captureText$promoText';
    _announce(statusMessage);
  }

  void _afterMove() {
    final win = RulesEngine.winner(board);
    if (win == playerColor) {
      status = GameStatus.playerWon;
      statusMessage = 'Você venceu!';
      _announce(statusMessage);
      notifyListeners();
      return;
    } else if (win == aiColor) {
      status = GameStatus.aiWon;
      statusMessage = 'O computador venceu.';
      _announce(statusMessage);
      notifyListeners();
      return;
    }

    turn = RulesEngine.opponent(turn);
    if (turn == aiColor) {
      statusMessage = 'Vez do computador.';
      notifyListeners();
      _announce(statusMessage);
      _playAi();
    } else {
      statusMessage = 'Sua vez.';
      notifyListeners();
      _announce(statusMessage);
    }
  }

  Future<void> _playAi() async {
    if (status != GameStatus.playing) return;
    aiThinking = true;
    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 450));
    final move = await compute(_aiCompute, _AiRequest(board.copy(), aiColor, difficulty));
    if (status != GameStatus.playing) {
      aiThinking = false;
      notifyListeners();
      return;
    }
    if (move == null) {
      status = GameStatus.playerWon;
      statusMessage = 'Computador sem movimentos. Você venceu!';
      aiThinking = false;
      _announce(statusMessage);
      notifyListeners();
      return;
    }
    _applyAndAnnounce(move, aiColor);
    aiThinking = false;
    notifyListeners();
    final win = RulesEngine.winner(board);
    if (win == aiColor) {
      status = GameStatus.aiWon;
      statusMessage = 'O computador venceu.';
      _announce(statusMessage);
      notifyListeners();
      return;
    } else if (win == playerColor) {
      status = GameStatus.playerWon;
      statusMessage = 'Você venceu!';
      _announce(statusMessage);
      notifyListeners();
      return;
    }
    turn = playerColor;
    final mustCapture = RulesEngine.legalMoves(board, playerColor).any((m) => m.isCapture);
    statusMessage = mustCapture ? 'Sua vez. Captura obrigatória.' : 'Sua vez.';
    _announce(statusMessage);
    notifyListeners();
  }

  String describePosition(Position pos) {
    final piece = board.pieceAt(pos);
    final coord = posLabel(pos);
    final pieceLabel = piece == null
        ? 'vazia'
        : piece.isKing
            ? (piece.isWhite ? 'dama branca' : 'dama preta')
            : (piece.isWhite ? 'peça branca' : 'peça preta');
    final sel = selected == pos ? ', selecionada' : '';
    final legalDest = isLegalDestination(pos) ? ', destino possível' : '';
    final last = (lastMove?.from == pos)
        ? ', origem da última jogada'
        : (lastMove?.to == pos)
            ? ', destino da última jogada'
            : '';
    return '$coord, $pieceLabel$sel$legalDest$last';
  }

  static String posLabel(Position pos) {
    final colLetter = String.fromCharCode('A'.codeUnitAt(0) + pos.col);
    final rowNum = 8 - pos.row;
    return '$colLetter$rowNum';
  }

  void announceStatus() {
    _announce(statusMessage);
  }

  void _announce(String message) {
    final view = WidgetsBinding.instance.platformDispatcher.views.first;
    SemanticsService.sendAnnouncement(view, message, TextDirection.ltr);
  }
}
