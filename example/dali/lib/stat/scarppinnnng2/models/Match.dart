// models/match.dart
import 'package:flutter/foundation.dart';

class Match {
  final String id;
  final Team homeTeam;
  final Team awayTeam;
  final int? winnerCode; // 1 = home win, 2 = away win, 3 = draw
    final int round;
      final Score  homeScore;
        final Score  awayScore;
          final int startTimestamp;
            final String stageId;






  Match({
    required this.id,
    required this.homeTeam,
    required this.awayTeam,
        required this.startTimestamp,
            required this.stageId,


    this.winnerCode,
    required this.round,
        required this.homeScore,
                required this.awayScore


  });

  factory Match.fromJson(Map<String, dynamic> json) {
    return Match(
      id: json['id'],
       homeScore: Score.fromJson(json['homeScore']),
      awayScore: Score.fromJson(json['awayScore']),
            startTimestamp: json['startTimestamp'],
      stageId: json['stage_id'],



      homeTeam: Team.fromJson(json['homeTeam']),
      awayTeam: Team.fromJson(json['awayTeam']),
      winnerCode: json['winnerCode'],
      round: _parseRound(json['roundInfo']['round']),

    );
  }
  static int _parseRound(dynamic round) {
    if (round is int) return round;
    if (round is String) return int.parse(round.split('-').last);
    return 0;
  }

  String getResultForTeam(String teamId) {
    if (homeTeam.id == teamId) {
      if (winnerCode == 1) return 'W';
      if (winnerCode == 2) return 'L';
      return 'D';
    } else if (awayTeam.id == teamId) {
      if (winnerCode == 2) return 'W';
      if (winnerCode == 1) return 'L';
      return 'D';
    }
    return '-';
  }
  
}

class Team {
  final String id;
  final String name;
  final String slug;
  final String shortName;

  Team({
    required this.id,
    required this.name,
    required this.slug,
    required this.shortName,
  });

  factory Team.fromJson(Map<String, dynamic> json) {
    return Team(
      id: json['id'],
      name: json['name'],
      slug: json['slug'],
      shortName: json['shortName'],
    );
  }
}


class Score {
  final int current;

  Score({required this.current});

  factory Score.fromJson(Map<String, dynamic> json) {
    return Score(
      current: json['current'] ?? 0,
    );
  }
}