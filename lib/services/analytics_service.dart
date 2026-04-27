import '../models/game_match.dart';

class PerformanceStats {
  final int totalMatches;
  final int wins;
  final int losses;
  final int draws;
  final double winRate;
  final double avgKda;
  final int totalKills;
  final int totalDeaths;
  final int totalAssists;
  final int totalPlaytimeMinutes;
  final Map<String, int> gameDistribution;
  final List<MapEntry<DateTime, double>> kdaTrend;
  final List<MapEntry<DateTime, int>> winsPerDay;
  final String? mostPlayedHero;
  final int currentStreak;

  PerformanceStats({
    required this.totalMatches,
    required this.wins,
    required this.losses,
    required this.draws,
    required this.winRate,
    required this.avgKda,
    required this.totalKills,
    required this.totalDeaths,
    required this.totalAssists,
    required this.totalPlaytimeMinutes,
    required this.gameDistribution,
    required this.kdaTrend,
    required this.winsPerDay,
    required this.mostPlayedHero,
    required this.currentStreak,
  });

  static PerformanceStats calculate(List<GameMatch> matches) {
    if (matches.isEmpty) {
      return PerformanceStats(
        totalMatches: 0,
        wins: 0,
        losses: 0,
        draws: 0,
        winRate: 0,
        avgKda: 0,
        totalKills: 0,
        totalDeaths: 0,
        totalAssists: 0,
        totalPlaytimeMinutes: 0,
        gameDistribution: {},
        kdaTrend: [],
        winsPerDay: [],
        mostPlayedHero: null,
        currentStreak: 0,
      );
    }

    int wins = 0, losses = 0, draws = 0;
    int totalK = 0, totalD = 0, totalA = 0, totalMin = 0;
    double sumKda = 0;
    final gameDist = <String, int>{};
    final heroDist = <String, int>{};
    final dailyWins = <DateTime, int>{};

    for (final m in matches) {
      switch (m.result) {
        case MatchResult.win:
          wins++;
          break;
        case MatchResult.loss:
          losses++;
          break;
        case MatchResult.draw:
          draws++;
          break;
      }
      totalK += m.kills;
      totalD += m.deaths;
      totalA += m.assists;
      totalMin += m.durationMinutes;
      sumKda += m.kda;
      gameDist[m.gameTitle] = (gameDist[m.gameTitle] ?? 0) + 1;
      heroDist[m.heroOrAgent] = (heroDist[m.heroOrAgent] ?? 0) + 1;

      final day = DateTime(m.playedAt.year, m.playedAt.month, m.playedAt.day);
      if (m.result == MatchResult.win) {
        dailyWins[day] = (dailyWins[day] ?? 0) + 1;
      }
    }

    final sorted = [...matches]
      ..sort((a, b) => a.playedAt.compareTo(b.playedAt));
    final kdaTrend = sorted.map((m) => MapEntry(m.playedAt, m.kda)).toList();

    final now = DateTime.now();
    final winsPerDay = <MapEntry<DateTime, int>>[];
    for (int i = 6; i >= 0; i--) {
      final d = DateTime(now.year, now.month, now.day - i);
      winsPerDay.add(MapEntry(d, dailyWins[d] ?? 0));
    }

    String? mostHero;
    int maxCount = 0;
    heroDist.forEach((h, c) {
      if (c > maxCount) {
        maxCount = c;
        mostHero = h;
      }
    });

    int streak = 0;
    for (final m in matches) {
      if (m.result == MatchResult.win) {
        if (streak < 0) break;
        streak++;
      } else if (m.result == MatchResult.loss) {
        if (streak > 0) break;
        streak--;
      } else {
        break;
      }
    }

    return PerformanceStats(
      totalMatches: matches.length,
      wins: wins,
      losses: losses,
      draws: draws,
      winRate: matches.isEmpty ? 0 : wins / matches.length,
      avgKda: matches.isEmpty ? 0 : sumKda / matches.length,
      totalKills: totalK,
      totalDeaths: totalD,
      totalAssists: totalA,
      totalPlaytimeMinutes: totalMin,
      gameDistribution: gameDist,
      kdaTrend: kdaTrend,
      winsPerDay: winsPerDay,
      mostPlayedHero: mostHero,
      currentStreak: streak,
    );
  }
}
