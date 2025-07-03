class Player2 {
  final String id;
  final String name;
  final String shortName;

  Player2({required this.id, required this.name, required this.shortName});

  factory Player2.fromJson(Map<String, dynamic> json) {
    return Player2(
      id: json['id'],
      name: json['name'],
      shortName: json['shortName'],
    );
  }
}

class Team2 {
  final String id;
  final String name;
  final String shortName;

  Team2({required this.id, required this.name, required this.shortName});

  factory Team2.fromJson(Map<String, dynamic> json) {
    return Team2(
      id: json['id'],
      name: json['name'],
      shortName: json['shortName'],
    );
  }
}

class PlayerStat {
  final Player2 player;
  final Team2 team;
  final double rating;
  final int goals;
  final int assists;
  final int appearances;

  PlayerStat({
    required this.player,
    required this.team,
    required this.rating,
    required this.goals,
    required this.assists,
    required this.appearances,
  });
}