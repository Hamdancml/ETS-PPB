import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:screenshot/screenshot.dart';
import 'package:intl/intl.dart';
import '../models/game_match.dart';
import '../services/match_service.dart';
import '../services/analytics_service.dart';
import '../services/screenshot_service.dart';
import '../widgets/stat_card.dart';
import '../utils/theme.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  final ScreenshotController _shotController = ScreenshotController();
  bool _sharing = false;

  Future<void> _captureAndShare() async {
    setState(() => _sharing = true);
    try {
      await ScreenshotService.captureAndShare(
        _shotController,
        text: '🎮 Cek performa e-sport gue di E-Sport Tracker!',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal screenshot: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ANALISIS PERFORMA'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            tooltip: 'Screenshot & Share',
            icon: _sharing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: kPrimaryColor))
                : const Icon(Icons.ios_share, color: kPrimaryColor),
            onPressed: _sharing ? null : _captureAndShare,
          ),
        ],
      ),
      body: StreamBuilder<List<GameMatch>>(
        stream: MatchService().streamUserMatches(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final matches = snap.data ?? [];
          final stats = PerformanceStats.calculate(matches);

          if (matches.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.bar_chart, size: 80, color: kMutedColor),
                    SizedBox(height: 16),
                    Text(
                      'Belum ada data untuk dianalisis',
                      style: TextStyle(color: kMutedColor, fontSize: 16),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Tambahkan minimal 1 match untuk melihat statistik performa kamu',
                      style: TextStyle(color: kMutedColor, fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          return Screenshot(
            controller: _shotController,
            child: Container(
              color: kBgColor,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Performance Report',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: kTextColor),
                      ),
                      Text(
                        DateFormat('dd MMM yyyy').format(DateTime.now()),
                        style:
                            const TextStyle(color: kMutedColor, fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          label: 'Total Playtime',
                          value: _formatPlaytime(stats.totalPlaytimeMinutes),
                          icon: Icons.schedule,
                          color: kPrimaryColor,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: StatCard(
                          label: 'Total K/D/A',
                          value:
                              '${stats.totalKills}/${stats.totalDeaths}/${stats.totalAssists}',
                          icon: Icons.military_tech,
                          color: kAccentColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _ChartCard(
                    title: 'Win / Loss / Draw Ratio',
                    height: 220,
                    child: _buildPieChart(stats),
                  ),
                  const SizedBox(height: 16),
                  _ChartCard(
                    title: 'KDA Trend',
                    subtitle: 'Perubahan KDA dari match ke match',
                    height: 240,
                    child: _buildKdaLineChart(stats),
                  ),
                  const SizedBox(height: 16),
                  _ChartCard(
                    title: 'Kemenangan 7 Hari Terakhir',
                    height: 220,
                    child: _buildWinsBarChart(stats),
                  ),
                  const SizedBox(height: 16),
                  _ChartCard(
                    title: 'Distribusi Game',
                    height: null,
                    child: Column(
                      children: stats.gameDistribution.entries
                          .map((e) => _GameDistRow(
                                game: e.key,
                                count: e.value,
                                total: stats.totalMatches,
                              ))
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (stats.mostPlayedHero != null)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            kPrimaryColor.withOpacity(0.2),
                            kAccentColor.withOpacity(0.2)
                          ],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border:
                            Border.all(color: kPrimaryColor.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.star,
                              color: kPrimaryColor, size: 32),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Most Played',
                                    style: TextStyle(
                                        color: kMutedColor, fontSize: 12)),
                                Text(
                                  stats.mostPlayedHero!,
                                  style: const TextStyle(
                                    color: kTextColor,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _formatPlaytime(int minutes) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    if (h == 0) return '${m}m';
    return '${h}h ${m}m';
  }

  Widget _buildPieChart(PerformanceStats stats) {
    final sections = <PieChartSectionData>[];
    if (stats.wins > 0) {
      sections.add(PieChartSectionData(
        value: stats.wins.toDouble(),
        color: kWinColor,
        title: '${stats.wins}',
        radius: 60,
        titleStyle:
            const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
      ));
    }
    if (stats.losses > 0) {
      sections.add(PieChartSectionData(
        value: stats.losses.toDouble(),
        color: kLossColor,
        title: '${stats.losses}',
        radius: 60,
        titleStyle:
            const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ));
    }
    if (stats.draws > 0) {
      sections.add(PieChartSectionData(
        value: stats.draws.toDouble(),
        color: kMutedColor,
        title: '${stats.draws}',
        radius: 60,
        titleStyle:
            const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ));
    }

    return Row(
      children: [
        Expanded(
          flex: 3,
          child: PieChart(
            PieChartData(
              sections: sections,
              centerSpaceRadius: 30,
              sectionsSpace: 3,
              startDegreeOffset: -90,
            ),
          ),
        ),
        Expanded(
          flex: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _legendRow('Win', kWinColor, stats.wins),
              const SizedBox(height: 8),
              _legendRow('Loss', kLossColor, stats.losses),
              const SizedBox(height: 8),
              _legendRow('Draw', kMutedColor, stats.draws),
              const SizedBox(height: 12),
              Text(
                'WR: ${(stats.winRate * 100).toStringAsFixed(1)}%',
                style: const TextStyle(
                    color: kPrimaryColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 14),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _legendRow(String label, Color color, int count) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 8),
        Text('$label: $count',
            style: const TextStyle(color: kTextColor, fontSize: 12)),
      ],
    );
  }

  Widget _buildKdaLineChart(PerformanceStats stats) {
    if (stats.kdaTrend.isEmpty) {
      return const Center(
          child: Text('Belum ada data', style: TextStyle(color: kMutedColor)));
    }

    final spots = <FlSpot>[];
    for (int i = 0; i < stats.kdaTrend.length; i++) {
      spots.add(FlSpot(i.toDouble(), stats.kdaTrend[i].value));
    }

    final maxY = spots.map((s) => s.y).reduce((a, b) => a > b ? a : b);

    return LineChart(
      LineChartData(
        minY: 0,
        maxY: (maxY * 1.2).clamp(1, double.infinity),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => FlLine(
            color: kMutedColor.withOpacity(0.15),
            strokeWidth: 1,
          ),
        ),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              getTitlesWidget: (value, meta) => Text(
                value.toStringAsFixed(1),
                style: const TextStyle(color: kMutedColor, fontSize: 10),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              interval:
                  (spots.length / 5).ceilToDouble().clamp(1, double.infinity),
              getTitlesWidget: (value, meta) {
                final i = value.toInt();
                if (i < 0 || i >= stats.kdaTrend.length) {
                  return const SizedBox.shrink();
                }
                return Text('M${i + 1}',
                    style: const TextStyle(color: kMutedColor, fontSize: 10));
              },
            ),
          ),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: kPrimaryColor,
            barWidth: 3,
            dotData: FlDotData(
              show: spots.length <= 20,
              getDotPainter: (spot, percent, barData, index) =>
                  FlDotCirclePainter(
                radius: 3,
                color: kAccentColor,
                strokeWidth: 0,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  kPrimaryColor.withOpacity(0.3),
                  kPrimaryColor.withOpacity(0.0),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWinsBarChart(PerformanceStats stats) {
    final maxWins = stats.winsPerDay
        .map((e) => e.value)
        .fold<int>(0, (a, b) => a > b ? a : b);

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: (maxWins + 1).toDouble(),
        minY: 0,
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              interval: 1,
              getTitlesWidget: (value, _) => Text(
                value.toInt().toString(),
                style: const TextStyle(color: kMutedColor, fontSize: 10),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (value, meta) {
                final i = value.toInt();
                if (i < 0 || i >= stats.winsPerDay.length) {
                  return const SizedBox.shrink();
                }
                final d = stats.winsPerDay[i].key;
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    DateFormat('E').format(d).substring(0, 1),
                    style: const TextStyle(color: kMutedColor, fontSize: 11),
                  ),
                );
              },
            ),
          ),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        barGroups: [
          for (int i = 0; i < stats.winsPerDay.length; i++)
            BarChartGroupData(x: i, barRods: [
              BarChartRodData(
                toY: stats.winsPerDay[i].value.toDouble(),
                color: kWinColor,
                width: 14,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(4)),
              ),
            ]),
        ],
      ),
    );
  }
}

/// Reusable card wrapper for chart sections.
class _ChartCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final double? height;
  final Widget child;

  const _ChartCard({
    required this.title,
    this.subtitle,
    required this.height,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kSurfaceColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  color: kTextColor,
                  fontSize: 15,
                  fontWeight: FontWeight.bold)),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(subtitle!,
                style: const TextStyle(color: kMutedColor, fontSize: 11)),
          ],
          const SizedBox(height: 12),
          SizedBox(height: height, child: child),
        ],
      ),
    );
  }
}

class _GameDistRow extends StatelessWidget {
  final String game;
  final int count;
  final int total;

  const _GameDistRow({
    required this.game,
    required this.count,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final pct = total == 0 ? 0.0 : count / total;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(game,
                  style: const TextStyle(
                      color: kTextColor,
                      fontWeight: FontWeight.w500,
                      fontSize: 13)),
              Text('$count match · ${(pct * 100).toStringAsFixed(0)}%',
                  style: const TextStyle(color: kMutedColor, fontSize: 11)),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: pct,
              minHeight: 6,
              backgroundColor: kBgColor,
              valueColor: const AlwaysStoppedAnimation(kPrimaryColor),
            ),
          ),
        ],
      ),
    );
  }
}
