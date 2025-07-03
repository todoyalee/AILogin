import 'package:dali/stat/scarppinnnng2/models/Round.dart';

class MatchEvent {
  final String id;
  final DateTime date;
  final String homeTeam;
  final String awayTeam;
  final int homeScore;
  final int awayScore;
  final String status;
  final int roundNumber;
  final String homeTeamId;
  final String awayTeamId;

  MatchEvent({
    required this.id,
    required this.date,
    required this.homeTeam,
    required this.awayTeam,
    required this.homeScore,
    required this.awayScore,
    required this.status,
    required this.roundNumber,
    required this.homeTeamId,
    required this.awayTeamId,
  });

  factory MatchEvent.fromJson(Map<String, dynamic> json) {
    return MatchEvent(
      id: json['id'],
      date: DateTime.fromMillisecondsSinceEpoch(json['startTimestamp'] * 1000),
      homeTeam: json['homeTeam']['name'],
      awayTeam: json['awayTeam']['name'],
      homeScore: json['homeScore']['current'] ?? 0,
      awayScore: json['awayScore']['current'] ?? 0,
      status: json['status']['description'],
      roundNumber: json['roundInfo']['round'] ?? 0,
      homeTeamId: json['homeTeam']['id'],
      awayTeamId: json['awayTeam']['id'],
    );
  }
}