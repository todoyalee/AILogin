import 'package:intl/intl.dart';

class SoccerMatch {
  final String id;
  final String homeTeamId;
  final String homeTeamName;
  final String awayTeamId;
  final String awayTeamName;
  final String awayTeamLogo;
  final int? winnerCode;
  final double? performancePoints;
  final DateTime? date;
  final int? homeScore;
  final int? awayScore;
  final String status;

  SoccerMatch({
    required this.id,
    required this.homeTeamId,
    required this.homeTeamName,
    required this.awayTeamId,
    required this.awayTeamName,
    required this.awayTeamLogo,
    this.winnerCode,
    required this.status,
    this.homeScore,
    this.awayScore,
    this.performancePoints,
    this.date,
  });

  factory SoccerMatch.fromJson(Map<String, dynamic> json) {
     final timestamp = json['startTimestamp'];
  final date = timestamp != null
      ? DateTime.fromMillisecondsSinceEpoch(timestamp * 1000)
      : null;

    return SoccerMatch(
      id: json['id']?.toString() ?? '',
            status: json['status']?.toString() ?? '',

      homeTeamId: json['homeTeam'] is Map
          ? (json['homeTeam']['id']?.toString() ?? '')
          : '',
      homeTeamName: json['homeTeam'] is Map
          ? (json['homeTeam']['name']?.toString() ?? '')
          : '',
      awayTeamId: json['awayTeam'] is Map
          ? (json['awayTeam']['id']?.toString() ?? '')
          : '',
      awayTeamName: json['awayTeam'] is Map
          ? (json['awayTeam']['name']?.toString() ?? '')
          : '',
      awayTeamLogo: _parseAwayTeamLogo(json),
      winnerCode: _toInt(json['winnerCode']),
      performancePoints: _toDouble(json['performancePoints']),
      homeScore: _parseScore(json['homeScore']),
      awayScore: _parseScore(json['awayScore']),
    date: date,
    );
  }

  static String _parseAwayTeamLogo(Map<String, dynamic> json) {
    // Try different possible locations for away team logo
    if (json['awayTeamLogo'] is String) {
      return json['awayTeamLogo'];
    } else if (json['awayTeamLogo'] is Map) {
      return json['awayTeamLogo']?['logo']?.toString() ?? '';
    } else if (json['awayTeam'] is Map) {
      return json['awayTeam']?['logo']?.toString() ?? '';
    }
    return '';
  }

  static int? _parseScore(dynamic scoreData) {
    if (scoreData == null) return null;
    
    if (scoreData is int) {
      return scoreData;
    } else if (scoreData is Map) {
      return _toInt(scoreData['current'] ?? scoreData['display']);
    } else if (scoreData is String) {
      return int.tryParse(scoreData);
    }
    return null;
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  SoccerMatch copyWith({double? performancePoints}) {
    return SoccerMatch(
      id: id,
      status: status,
      homeTeamId: homeTeamId,
      homeTeamName: homeTeamName,
      awayTeamId: awayTeamId,
      awayTeamName: awayTeamName,
      awayTeamLogo: awayTeamLogo,
      winnerCode: winnerCode,
      homeScore: homeScore,
      awayScore: awayScore,
      performancePoints: performancePoints ?? this.performancePoints,
      date: date,
    );
  }

  /// Get result from the perspective of a specific team (W/L/D)
  String getResultForTeam(String teamId) {
    if (teamId == homeTeamId) {
      if (winnerCode == 1) return 'W';
      if (winnerCode == 2) return 'L';
      return 'D';
    } else if (teamId == awayTeamId) {
      if (winnerCode == 2) return 'W';
      if (winnerCode == 1) return 'L';
      return 'D';
    }
    return '-'; // Team not involved
  }

  /// Format the date into a human-readable string
  String get formattedDate {
    return date != null
        ? DateFormat('MMM dd, yyyy').format(date!)
        : 'Date N/A';
  }
}