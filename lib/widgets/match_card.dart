import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/game_match.dart';
import '../utils/theme.dart';

class MatchCard extends StatelessWidget {
  final GameMatch match;
  final VoidCallback? onTap;

  const MatchCard({super.key, required this.match, this.onTap});

  Color get _resultColor {
    switch (match.result) {
      case MatchResult.win:
        return kWinColor;
      case MatchResult.loss:
        return kLossColor;
      case MatchResult.draw:
        return kMutedColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top row: result badge + date
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _resultColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: _resultColor, width: 1),
                    ),
                    child: Text(
                      match.result.label,
                      style: TextStyle(
                        color: _resultColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    DateFormat('dd MMM · HH:mm').format(match.playedAt),
                    style: const TextStyle(color: kMutedColor, fontSize: 11),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Game + hero
              Text(
                match.gameTitle,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: kTextColor,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${match.heroOrAgent} · ${match.durationMinutes} min',
                style: const TextStyle(color: kMutedColor, fontSize: 12),
              ),
              const SizedBox(height: 10),

              // KDA row
              Row(
                children: [
                  _statMini('K', match.kills.toString(), kWinColor),
                  const SizedBox(width: 10),
                  _statMini('D', match.deaths.toString(), kLossColor),
                  const SizedBox(width: 10),
                  _statMini('A', match.assists.toString(), kPrimaryColor),
                  const Spacer(),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: kPrimaryColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'KDA ${match.kda.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: kPrimaryColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),

              if (match.notes.isNotEmpty) ...[
                const SizedBox(height: 10),
                const Divider(color: kMutedColor, height: 1),
                const SizedBox(height: 8),
                Text(
                  match.notes,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: kMutedColor,
                      fontSize: 12,
                      fontStyle: FontStyle.italic),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _statMini(String label, String value, Color color) {
    return Row(
      children: [
        Text(label, style: TextStyle(color: color, fontSize: 11)),
        const SizedBox(width: 4),
        Text(value,
            style: const TextStyle(
                color: kTextColor, fontWeight: FontWeight.bold, fontSize: 14)),
      ],
    );
  }
}
