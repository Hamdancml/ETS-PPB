import 'package:cloud_firestore/cloud_firestore.dart';

enum MatchResult { win, loss, draw }

extension MatchResultX on MatchResult {
  String get label {
    switch (this) {
      case MatchResult.win:
        return 'WIN';
      case MatchResult.loss:
        return 'LOSS';
      case MatchResult.draw:
        return 'DRAW';
    }
  }

  static MatchResult fromString(String s) {
    return MatchResult.values.firstWhere(
      (e) => e.name == s,
      orElse: () => MatchResult.loss,
    );
  }
}

class GameMatch {
  final String? id;
  final String userId;
  final String gameTitle;
  final String heroOrAgent;
  final MatchResult result;
  final int kills;
  final int deaths;
  final int assists;
  final int durationMinutes;
  final DateTime playedAt;
  final String notes;

  GameMatch({
    this.id,
    required this.userId,
    required this.gameTitle,
    required this.heroOrAgent,
    required this.result,
    required this.kills,
    required this.deaths,
    required this.assists,
    required this.durationMinutes,
    required this.playedAt,
    this.notes = '',
  });

  double get kda {
    if (deaths == 0) return (kills + assists).toDouble();
    return (kills + assists) / deaths;
  }

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'gameTitle': gameTitle,
        'heroOrAgent': heroOrAgent,
        'result': result.name,
        'kills': kills,
        'deaths': deaths,
        'assists': assists,
        'durationMinutes': durationMinutes,
        'playedAt': Timestamp.fromDate(playedAt),
        'notes': notes,
      };

  factory GameMatch.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return GameMatch(
      id: doc.id,
      userId: data['userId'] ?? '',
      gameTitle: data['gameTitle'] ?? '',
      heroOrAgent: data['heroOrAgent'] ?? '',
      result: MatchResultX.fromString(data['result'] ?? 'loss'),
      kills: data['kills'] ?? 0,
      deaths: data['deaths'] ?? 0,
      assists: data['assists'] ?? 0,
      durationMinutes: data['durationMinutes'] ?? 0,
      playedAt: (data['playedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      notes: data['notes'] ?? '',
    );
  }

  GameMatch copyWith({
    String? id,
    String? gameTitle,
    String? heroOrAgent,
    MatchResult? result,
    int? kills,
    int? deaths,
    int? assists,
    int? durationMinutes,
    DateTime? playedAt,
    String? notes,
  }) {
    return GameMatch(
      id: id ?? this.id,
      userId: userId,
      gameTitle: gameTitle ?? this.gameTitle,
      heroOrAgent: heroOrAgent ?? this.heroOrAgent,
      result: result ?? this.result,
      kills: kills ?? this.kills,
      deaths: deaths ?? this.deaths,
      assists: assists ?? this.assists,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      playedAt: playedAt ?? this.playedAt,
      notes: notes ?? this.notes,
    );
  }
}
