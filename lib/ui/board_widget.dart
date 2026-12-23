import 'package:flutter/material.dart';
import '../game/game_controller.dart';
import '../models/position.dart';
import '../theme/app_theme.dart';
import 'piece_widget.dart';

class BoardWidget extends StatelessWidget {
  final GameController controller;

  const BoardWidget({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final boardSize = constraints.maxWidth < constraints.maxHeight
            ? constraints.maxWidth
            : constraints.maxHeight;
        final squareSize = boardSize / 8;
        return Center(
          child: SizedBox(
            width: boardSize,
            height: boardSize,
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: AppTheme.accent, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.5),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                children: List.generate(8, (row) {
                  return Row(
                    children: List.generate(8, (col) {
                      return _buildSquare(context, row, col, squareSize);
                    }),
                  );
                }),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSquare(BuildContext context, int row, int col, double size) {
    final pos = Position(row, col);
    final isDark = (row + col) % 2 == 1;
    final piece = controller.board.pieceAt(pos);
    final isSelected = controller.selected == pos;
    final isLegalDest = controller.isLegalDestination(pos);
    final isLastFrom = controller.lastMove?.from == pos;
    final isLastTo = controller.lastMove?.to == pos;

    Color bg = isDark ? AppTheme.darkSquare : AppTheme.lightSquare;
    if (isDark && (isLastFrom || isLastTo)) {
      bg = Color.lerp(bg, AppTheme.lastMove, 0.55)!;
    }
    if (isSelected) {
      bg = Color.lerp(bg, AppTheme.selected, 0.7)!;
    }

    final canTap = isDark &&
        controller.status == GameStatus.playing &&
        !controller.aiThinking &&
        controller.turn == controller.playerColor &&
        ((piece != null && piece.color == controller.playerColor) || isLegalDest);

    final hint = _hintFor(pos, piece != null, isLegalDest, isSelected);

    return Semantics(
      container: true,
      button: isDark,
      enabled: canTap,
      selected: isSelected,
      label: controller.describePosition(pos),
      hint: hint,
      onTap: canTap ? () => controller.select(pos) : null,
      excludeSemantics: true,
      child: InkWell(
        onTap: canTap ? () => controller.select(pos) : null,
        child: Container(
          width: size,
          height: size,
          color: bg,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (col == 0)
                Positioned(
                  left: 2,
                  top: 1,
                  child: Text(
                    '${8 - row}',
                    style: TextStyle(
                      fontSize: size * 0.18,
                      fontWeight: FontWeight.bold,
                      color: isDark
                          ? AppTheme.lightSquare.withValues(alpha: 0.8)
                          : AppTheme.darkSquare.withValues(alpha: 0.8),
                    ),
                  ),
                ),
              if (row == 7)
                Positioned(
                  right: 2,
                  bottom: 1,
                  child: Text(
                    String.fromCharCode('A'.codeUnitAt(0) + col),
                    style: TextStyle(
                      fontSize: size * 0.18,
                      fontWeight: FontWeight.bold,
                      color: isDark
                          ? AppTheme.lightSquare.withValues(alpha: 0.8)
                          : AppTheme.darkSquare.withValues(alpha: 0.8),
                    ),
                  ),
                ),
              if (isLegalDest)
                Container(
                  width: size * 0.32,
                  height: size * 0.32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.legal.withValues(alpha: 0.85),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.legal.withValues(alpha: 0.5),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
              if (piece != null)
                PieceWidget(piece: piece, size: size * 0.78),
              if (isSelected)
                Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    border: Border.all(color: AppTheme.legal, width: 3),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _hintFor(Position pos, bool hasPiece, bool isLegalDest, bool isSelected) {
    if (controller.status != GameStatus.playing) return 'Jogo encerrado.';
    if (controller.aiThinking || controller.turn != controller.playerColor) {
      return 'Aguarde a vez do computador.';
    }
    if (isLegalDest) return 'Toque duas vezes para mover para cá.';
    if (isSelected) return 'Selecionada. Toque em um destino destacado.';
    if (hasPiece) return 'Toque duas vezes para selecionar esta peça.';
    return 'Casa vazia.';
  }
}
