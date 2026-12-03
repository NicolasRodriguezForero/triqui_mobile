import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/theme/theme_provider.dart';
import '../../core/storage/game_stats.dart';

// Widget de estadísticas
class StatsWidget extends StatelessWidget {
  const StatsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;

    return FutureBuilder<List<int>>(
      future: Future.wait([
        GameStats.getXWins(),
        GameStats.getOWins(),
        GameStats.getDraws(),
      ]),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const CircularProgressIndicator();
        }

        final xWins = snapshot.data![0];
        final oWins = snapshot.data![1];
        final draws = snapshot.data![2];

        return Container(
          padding: const EdgeInsets.all(20),
          margin: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1a1a3e) : Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: isDark
                ? Border.all(color: const Color(0xFF00FFFF), width: 2)
                : null,
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? const Color(0xFF00FFFF).withValues(alpha: 0.3)
                    : Colors.black.withValues(alpha: 0.1),
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Column(
            children: [
              Text(
                'Estadísticas',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isDark ? const Color(0xFF00FFFF) : Colors.black,
                ),
              ),
              const SizedBox(height: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStat('X', xWins, Colors.red, isDark),
                  _buildStat('O', oWins, Colors.blue, isDark),
                  _buildStat('=', draws, Colors.grey, isDark),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStat(String label, int value, Color color, bool isDark) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          value.toString(),
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black,
          ),
        ),
      ],
    );
  }
}
