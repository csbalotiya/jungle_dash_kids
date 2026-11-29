
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../services/score_storage.dart';
import 'game_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _storage = ScoreStorage();
  int _bestScore = 0;

  @override
  void initState() {
    super.initState();
    _loadBest();
  }

  Future<void> _loadBest() async {
    final score = await _storage.loadBestScore();
    if (mounted) {
      setState(() => _bestScore = score);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF82DFF0),
              Color(0xFFB9F0B1),
              Color(0xFF258D59),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgPicture.asset(
                    'assets/images/jungle_dash_logo.svg',
                    width: 320,
                    height: 120,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'KIDS ADVENTURE',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF286A43),
                      letterSpacing: 3,
                    ),
                  ),
                  const SizedBox(height: 30),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.82),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'YOUR BEST RUN',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF397052),
                          ),
                        ),
                        Text(
                          '$_bestScore',
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFFE18A13),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: 220,
                    height: 60,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const GameScreen(),
                          ),
                        );

                        await _loadBest();
                      },
                      icon: const Icon(
                        Icons.play_arrow_rounded,
                        size: 30,
                      ),
                      label: const Text(
                        'PLAY NOW',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFFC83D),
                        foregroundColor: const Color(0xFF573A0C),
                        elevation: 5,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(22),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Tap JUMP to leap over jungle surprises!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF164D35),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
