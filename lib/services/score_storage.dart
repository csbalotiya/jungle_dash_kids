import 'package:shared_preferences/shared_preferences.dart';

class ScoreStorage {
  static const _bestScoreKey = 'best_score';

  Future<int> loadBestScore() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_bestScoreKey) ?? 0;
  }

  Future<int> saveIfBest(int score) async {
    final prefs = await SharedPreferences.getInstance();
    final currentBest = prefs.getInt(_bestScoreKey) ?? 0;
    if (score > currentBest) {
      await prefs.setInt(_bestScoreKey, score);
      return score;
    }
    return currentBest;
  }
}
