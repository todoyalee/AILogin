import 'dart:convert';
import 'package:http/http.dart' as http;
import 'player_model.dart';

class ApiService {
  static const String _baseUrl = "https://api.unik8s.com/api/v1/football";

  static Future<List<PlayerStat>> fetchTopPlayers({
    required String tournamentId,
    required String seasonId,
  }) async {
    final response = await http.get(
      Uri.parse("$_baseUrl/unique-tournament/$tournamentId/season/$seasonId/top-players/overall"),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body)['data']['topPlayers'];
      return _parsePlayerStats(data);
    } else {
      throw Exception('Failed to load data');
    }
  }

  static List<PlayerStat> _parsePlayerStats(Map<String, dynamic> data) {
    final List<PlayerStat> stats = [];

    // Process ratings
    for (var stat in data['rating']) {
      stats.add(PlayerStat(
        player: Player.fromJson(stat['player']),
        team: Team.fromJson(stat['team']),
        rating: stat['stat'].toDouble(),
        goals: 0, // Placeholder
        assists: 0, // Placeholder
        appearances: stat['statistics']['appearances'],
      ));
    }

    // Merge goals and assists
    _mergeStats(data['goals'], stats, isGoals: true);
    _mergeStats(data['assists'], stats, isGoals: false);

    return stats;
  }

  static void _mergeStats(List<dynamic> statsList, List<PlayerStat> existingStats, {required bool isGoals}) {
    for (var stat in statsList) {
      final playerId = stat['player']['id'];
      final index = existingStats.indexWhere((s) => s.player.id == playerId);
      if (index != -1) {
        final existing = existingStats[index];
        existingStats[index] = existing.copyWith(
          goals: isGoals ? stat['stat'] : existing.goals,
          assists: !isGoals ? stat['stat'] : existing.assists,
        );
      }
    }
  }
}

extension PlayerStatExtension on PlayerStat {
  PlayerStat copyWith({int? goals, int? assists}) {
    return PlayerStat(
      player: player,
      team: team,
      rating: rating,
      goals: goals ?? this.goals,
      assists: assists ?? this.assists,
      appearances: appearances,
    );
  }
}