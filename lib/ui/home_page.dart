import 'package:flutter/material.dart';
import '../game/ai_player.dart';
import '../game/game_controller.dart';
import '../theme/app_theme.dart';
import 'board_widget.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final GameController controller = GameController();

  @override
  void initState() {
    super.initState();
    controller.addListener(_onChange);
  }

  void _onChange() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    controller.removeListener(_onChange);
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Damas'),
        actions: [
          Semantics(
            button: true,
            label: 'Reiniciar jogo',
            child: IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Reiniciar jogo',
              onPressed: _confirmNewGame,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > constraints.maxHeight;
              final status = _buildStatus();
              final board = Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: BoardWidget(controller: controller),
                ),
              );
              final controls = _buildControls();
              if (isWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(flex: 3, child: board),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [status, const SizedBox(height: 12), controls],
                        ),
                      ),
                    ),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  status,
                  board,
                  controls,
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildStatus() {
    final thinking = controller.aiThinking;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppTheme.accent.withValues(alpha: 0.4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              controller.statusMessage,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                _chip('Você: brancas'),
                const SizedBox(width: 8),
                _chip('Computador: pretas'),
                const Spacer(),
                if (thinking)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(text, style: const TextStyle(fontSize: 13)),
    );
  }

  Widget _buildControls() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text('Dificuldade:', style: TextStyle(fontSize: 16)),
            ),
            Semantics(
              label: 'Dificuldade do computador',
              child: DropdownButton<Difficulty>(
                value: controller.difficulty,
                dropdownColor: AppTheme.surface,
                items: Difficulty.values.map((d) {
                  return DropdownMenuItem<Difficulty>(
                    value: d,
                    child: Text(GameController.difficultyLabel(d)),
                  );
                }).toList(),
                onChanged: (d) {
                  if (d != null) controller.setDifficulty(d);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ElevatedButton.icon(
              onPressed: _confirmNewGame,
              icon: const Icon(Icons.refresh),
              label: const Text('Novo jogo'),
            ),
            OutlinedButton.icon(
              onPressed: controller.announceStatus,
              icon: const Icon(Icons.volume_up),
              label: const Text('Repetir status'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.accent,
                side: const BorderSide(color: AppTheme.accent),
                minimumSize: const Size(48, 48),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Text(
          'Toque em uma peça branca para selecionar e toque em uma casa destacada para mover. Captura é obrigatória.',
          style: TextStyle(fontSize: 13, color: Colors.white70),
        ),
      ],
    );
  }

  Future<void> _confirmNewGame() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('Novo jogo'),
        content: const Text('Deseja iniciar um novo jogo?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Iniciar'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      controller.newGame();
    }
  }
}
