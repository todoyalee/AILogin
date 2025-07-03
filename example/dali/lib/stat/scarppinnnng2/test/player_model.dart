class Player {
  final String id;
  final String name;
  final String shortName;

  Player({required this.id, required this.name, required this.shortName});

  factory Player.fromJson(Map<String, dynamic> json) {
    return Player(
      id: json['id'],
      name: json['name'],
      shortName: json['shortName'],
    );
  }
}

class Team {
  final String id;
  final String name;
  final String shortName;

  Team({required this.id, required this.name, required this.shortName});

  factory Team.fromJson(Map<String, dynamic> json) {
    return Team(
      id: json['id'],
      name: json['name'],
      shortName: json['shortName'],
    );
  }
}

class PlayerStat {
  final Player player;
  final Team team;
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