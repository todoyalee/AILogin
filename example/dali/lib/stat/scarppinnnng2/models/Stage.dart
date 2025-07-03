// models/standing.dart
class Standing {
  final int position;
  final Team team;
  final int matches;
  final int wins;
  final int draws;
  final int losses;
  final int scoresFor;
  final int scoresAgainst;
  final int scoresDiff;
  final int points;

  Standing({
    required this.position,
    required this.team,
    required this.matches,
    required this.wins,
    required this.draws,
    required this.losses,
    required this.scoresFor,
    required this.scoresAgainst,
    required this.scoresDiff,
    required this.points,
  });

  factory Standing.fromJson(Map<String, dynamic> json) {
    return Standing(
      position: json['position'],
      team: Team.fromJson(json['team']),
      matches: json['matches'],
      wins: json['wins'],
      draws: json['draws'],
      losses: json['losses'],
      scoresFor: json['scoresFor'],
      scoresAgainst: json['scoresAgainst'],
      scoresDiff: json['scoresDiff'],
      points: json['points'],
    );
  }
}

class Team {
  final String id;
  final String name;
  final String? shortName;
  final String? logo;

  Team({
    required this.id,
    required this.name,
    this.shortName,
    this.logo,
  });

  factory Team.fromJson(Map<String, dynamic> json) {
    return Team(
      id: json['id'],
      name: json['name'],
      shortName: json['short_name'],
      logo: json['logo'],
    );
  }
}