import 'package:flutter/material.dart';
import '../models/piece.dart';
import '../theme/app_theme.dart';

class PieceWidget extends StatelessWidget {
  final Piece piece;
  final double size;

  const PieceWidget({super.key, required this.piece, required this.size});

  @override
  Widget build(BuildContext context) {
    final isWhite = piece.isWhite;
    final base = isWhite ? AppTheme.whitePiece : AppTheme.blackPiece;
    final edge = isWhite ? AppTheme.whitePieceEdge : AppTheme.blackPieceEdge;
    return Semantics(
      excludeSemantics: true,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [Color.lerp(base, Colors.white, 0.25)!, base, edge],
            stops: const [0.0, 0.65, 1.0],
            center: const Alignment(-0.3, -0.35),
          ),
          border: Border.all(color: edge, width: size * 0.06),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.45),
              blurRadius: size * 0.12,
              offset: Offset(size * 0.04, size * 0.06),
            ),
          ],
        ),
        child: Center(
          child: piece.isKing
              ? Icon(
                  Icons.workspace_premium,
                  size: size * 0.55,
                  color: isWhite ? const Color(0xFF8A6A1F) : AppTheme.accent,
                )
              : Container(
                  width: size * 0.55,
                  height: size * 0.55,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: edge.withValues(alpha: 0.7),
                      width: size * 0.05,
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}
