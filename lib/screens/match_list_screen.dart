import 'package:flutter/material.dart';
import '../models/game_match.dart';
import '../services/match_service.dart';
import '../widgets/match_card.dart';
import '../utils/theme.dart';
import 'add_edit_match_screen.dart';

class MatchListScreen extends StatelessWidget {
  const MatchListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final matchService = MatchService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('RIWAYAT MATCH'),
        automaticallyImplyLeading: false,
      ),
      body: StreamBuilder<List<GameMatch>>(
        stream: matchService.streamUserMatches(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(
              child: Text('Error: ${snap.error}',
                  style: const TextStyle(color: kLossColor)),
            );
          }
          final matches = snap.data ?? [];
          if (matches.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.sports_esports, size: 80, color: kMutedColor),
                  SizedBox(height: 16),
                  Text(
                    'Belum ada match',
                    style: TextStyle(
                        fontSize: 18,
                        color: kMutedColor,
                        fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text('Tap tombol + untuk menambah match pertama',
                      style: TextStyle(color: kMutedColor)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            itemCount: matches.length,
            itemBuilder: (context, i) {
              final m = matches[i];
              return Dismissible(
                key: Key(m.id ?? i.toString()),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 24),
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    color: kLossColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child:
                      const Icon(Icons.delete, color: Colors.white, size: 32),
                ),
                confirmDismiss: (_) => _confirmDelete(context),
                onDismissed: (_) async {
                  await matchService.deleteMatch(m.id!);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Match dihapus')),
                    );
                  }
                },
                child: MatchCard(
                  match: m,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddEditMatchScreen(existing: m),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<bool?> _confirmDelete(BuildContext context) async {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kSurfaceColor,
        title: const Text('Hapus match?'),
        content: const Text('Data match akan dihapus permanen dari Firebase.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal', style: TextStyle(color: kMutedColor)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus', style: TextStyle(color: kLossColor)),
          ),
        ],
      ),
    );
  }
}
