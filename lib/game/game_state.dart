
class GameState {
  const GameState({
    required this.score,
    required this.lives,
    required this.isGameOver,
    this.diamonds = 0,
    this.powerSeconds = 0,
  });

  final int score;
  final int lives;
  final bool isGameOver;
  final int diamonds;
  final double powerSeconds;

  bool get hasPower => powerSeconds > 0;
}
