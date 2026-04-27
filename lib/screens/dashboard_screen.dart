import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/game_match.dart';
import '../services/match_service.dart';
import '../services/analytics_service.dart';
import '../widgets/stat_card.dart';
import '../widgets/match_card.dart';
import '../utils/theme.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final matchService = MatchService();
    final user = FirebaseAuth.instance.currentUser;
    final displayName = user?.displayName ?? 'Gamer';

    return Scaffold(
      appBar: AppBar(
        title: const Text('DASHBOARD'),
        automaticallyImplyLeading: false,
      ),
      body: StreamBuilder<List<GameMatch>>(
        stream: matchService.streamUserMatches(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final matches = snap.data ?? [];
          final stats = PerformanceStats.calculate(matches);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Greeting
                Text('Halo, $displayName 👋',
                    style: const TextStyle(fontSize: 14, color: kMutedColor)),
                const SizedBox(height: 4),
                const Text(
                  'Siap main hari ini?',
                  style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: kTextColor),
                ),
                const SizedBox(height: 20),

                // Quick stats grid
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.4,
                  children: [
                    StatCard(
                      label: 'Total Match',
                      value: stats.totalMatches.toString(),
                      icon: Icons.videogame_asset,
                      color: kPrimaryColor,
                    ),
                    StatCard(
                      label: 'Win Rate',
                      value: '${(stats.winRate * 100).toStringAsFixed(1)}%',
                      icon: Icons.emoji_events,
                      color: kWinColor,
                    ),
                    StatCard(
                      label: 'Avg KDA',
                      value: stats.avgKda.toStringAsFixed(2),
                      icon: Icons.trending_up,
                      color: kAccentColor,
                    ),
                    StatCard(
                      label: 'Streak',
                      value: _formatStreak(stats.currentStreak),
                      icon: stats.currentStreak >= 0
                          ? Icons.local_fire_department
                          : Icons.water_drop,
                      color: stats.currentStreak >= 0 ? kWinColor : kLossColor,
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // W / L / D chip row
                Row(
                  children: [
                    _resultChip('WINS', stats.wins, kWinColor),
                    const SizedBox(width: 8),
                    _resultChip('LOSSES', stats.losses, kLossColor),
                    const SizedBox(width: 8),
                    _resultChip('DRAWS', stats.draws, kMutedColor),
                  ],
                ),
                const SizedBox(height: 24),

                // Recent matches header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Match Terbaru',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: kTextColor)),
                    Text('${matches.length} total',
                        style: const TextStyle(color: kMutedColor)),
                  ],
                ),
                const SizedBox(height: 12),

                if (matches.isEmpty)
                  _emptyState()
                else
                  ...matches.take(5).map((m) => MatchCard(match: m)),

                const SizedBox(height: 80),
              ],
            ),
          );
        },
      ),
    );
  }

  String _formatStreak(int s) {
    if (s == 0) return '0';
    return s > 0 ? '$s W' : '${s.abs()} L';
  }

  Widget _resultChip(String label, int count, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Text(count.toString(),
                style: TextStyle(
                    fontSize: 20, fontWeight: FontWeight.bold, color: color)),
            Text(label,
                style: TextStyle(fontSize: 11, color: color.withOpacity(0.9))),
          ],
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: kSurfaceColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(
        children: [
          Icon(Icons.videogame_asset_off, size: 48, color: kMutedColor),
          SizedBox(height: 12),
          Text('Belum ada match tercatat',
              style: TextStyle(color: kMutedColor, fontSize: 14)),
          SizedBox(height: 4),
          Text('Tap tab Riwayat untuk menambah match pertamamu',
              textAlign: TextAlign.center,
              style: TextStyle(color: kMutedColor, fontSize: 12)),
        ],
      ),
    );
  }
}
