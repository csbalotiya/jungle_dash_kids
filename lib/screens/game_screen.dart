
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../game/game_state.dart';
import '../game/jungle_game.dart';
import '../services/score_storage.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final _storage = ScoreStorage();

  late final JungleGame _game;

  GameState _state = const GameState(
    score: 0,
    lives: 3,
    isGameOver: false,
  );

  bool _showGameOver = false;
  int _bestScore = 0;

  @override
  void initState() {
    super.initState();

    _game = JungleGame(
      onStateChanged: (state) {
        if (mounted) {
          setState(() => _state = state);
        }
      },
      onGameOver: _handleGameOver,
    )..start();

    _loadBest();
  }

  Future<void> _loadBest() async {
    final best = await _storage.loadBestScore();

    if (mounted) {
      setState(() => _bestScore = best);
    }
  }

  Future<void> _handleGameOver(int score) async {
    final best = await _storage.saveIfBest(score);

    if (!mounted) return;

    setState(() {
      _bestScore = best;
      _showGameOver = true;
    });
  }

  void _restart() {
    setState(() {
      _showGameOver = false;

      _state = const GameState(
        score: 0,
        lives: 3,
        isGameOver: false,
      );
    });

    _game.start();
  }

  @override
  Widget build(BuildContext context) {
    final powerActive = _state.hasPower;

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: GameWidget(game: _game),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Row(
                    children: [
                      _hudPill(
                        '❤  ${_state.lives}',
                        const Color(0xFFE64B55),
                      ),

                      const Spacer(),

                      _hudPill(
                        '💎  ${_state.diamonds}',
                        const Color(0xFF1499B9),
                      ),

                      const SizedBox(width: 7),

                      _hudPill(
                        '⭐  ${_state.score}',
                        const Color(0xFF8B5A0A),
                      ),

                      const SizedBox(width: 6),

                      IconButton.filledTonal(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        icon: const Icon(Icons.home_rounded),
                        tooltip: 'Home',
                      ),
                    ],
                  ),

                  if (powerActive)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: _powerIndicator(),
                    ),

                  const Spacer(),

                  Align(
                    alignment: Alignment.bottomRight,
                    child: Padding(
                      padding: const EdgeInsets.only(
                        bottom: 18,
                        right: 8,
                      ),
                      child: SizedBox(
                        width: 104,
                        height: 104,
                        child: ElevatedButton(
                          onPressed:
                              _showGameOver ? null : _game.jump,
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                const Color(0xFFFFD34E),
                            foregroundColor:
                                const Color(0xFF573A0C),
                            shape: const CircleBorder(),
                            elevation: 7,
                          ),
                          child: const Text(
                            'JUMP',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (_showGameOver)
            Positioned.fill(
              child: ColoredBox(
                color: Colors.black54,
                child: Center(
                  child: Container(
                    margin: const EdgeInsets.all(28),
                    padding: const EdgeInsets.all(26),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF4D2),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: const Color(0xFFFFC83D),
                        width: 5,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'GREAT TRY!',
                          style: TextStyle(
                            fontSize: 29,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF176C42),
                          ),
                        ),

                        const SizedBox(height: 10),

                        Text(
                          'Score: ${_state.score}',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),

                        Text(
                          'Best: $_bestScore',
                          style: const TextStyle(
                            fontSize: 18,
                            color: Color(0xFF9B6812),
                            fontWeight: FontWeight.w800,
                          ),
                        ),

                        const SizedBox(height: 20),

                        ElevatedButton.icon(
                          onPressed: _restart,
                          icon: const Icon(Icons.replay_rounded),
                          label: const Text('PLAY AGAIN'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                const Color(0xFFFFC83D),
                            foregroundColor:
                                const Color(0xFF573A0C),
                          ),
                        ),

                        TextButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                          child: const Text('HOME'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _powerIndicator() {
    final seconds = _state.powerSeconds.ceil();

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF103E69).withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: const Color(0xFF67E9FF),
          width: 2,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.bolt_rounded,
            color: Color(0xFFFFE45C),
            size: 25,
          ),

          const SizedBox(width: 7),

          const Text(
            'MAGIC POWER',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              letterSpacing: 1,
            ),
          ),

          const SizedBox(width: 10),

          Text(
            '${seconds}s',
            style: const TextStyle(
              color: Color(0xFF7CEBFF),
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _hudPill(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w900,
          color: color,
        ),
      ),
    );
  }
}
