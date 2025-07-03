class Player {
  final String id;
  final String name;
  final String position;
  final int shirtNumber;
  final Country country;
  final DateTime dateOfBirth;
  final int height;
  final String preferredFoot;
  final int marketValue;
  final Team team;
  final Country nationality;

  Player({
    required this.id,
    required this.name,
    required this.position,
    required this.shirtNumber,
    required this.country,
    required this.dateOfBirth,
    required this.height,
    required this.preferredFoot,
    required this.marketValue,
    required this.team,
    required this.nationality,
  });

 factory Player.fromJson(Map<String, dynamic> json) {
  return Player(
    id: json['id']?.toString() ?? '',
    name: json['name']?.toString() ?? 'Unknown',
    position: json['position']?.toString() ?? '',
    shirtNumber: int.tryParse(json['shirtNumber']?.toString() ?? '') ?? 0,
    country: Country.fromJson(json['country'] as Map<String, dynamic>?),
    dateOfBirth: DateTime.fromMillisecondsSinceEpoch(
        (int.tryParse(json['dateOfBirthTimestamp']?.toString() ?? '0') ?? 0) * 1000,
    // height: int.tryParse(json['height']?.toString() ?? '') ?? 0,
    // preferredFoot: json['preferredFoot']?.toString() ?? '',
    // marketValue: int.tryParse(json['proposedMarketValue']?.toString() ?? '') ?? 0,
    // team: Team.fromJson(json['team'] as Map<String, dynamic>?),
    // nationality: Country.fromJson(json['nationality'] as Map<String, dynamic>?),
  ), height: int.tryParse(json['height']?.toString() ?? '') ?? 0,  preferredFoot: json['preferredFoot']?.toString() ?? '',    marketValue: int.tryParse(json['proposedMarketValue']?.toString() ?? '') ?? 0,
    team: Team.fromJson(json['team'] as Map<String, dynamic>?),
     nationality: Country.fromJson(json['nationality'] as Map<String, dynamic>?),
);
}
  String get positionAbbreviation {
    if (position.isEmpty) return '';
    return position[0];
  }
}

class Country {
  final String id;
  final String name;

  Country({required this.id, required this.name});

  factory Country.fromJson(Map<String, dynamic>? json) {
    return Country(
      id: json?['id']?.toString() ?? '', // Handle null and type conversion
      name: json?['name']?.toString() ?? '',
    );
  }
}

class Team {
  final String id;
  final String name;

  Team({required this.id, required this.name});

  factory Team.fromJson(Map<String, dynamic>? json) {
    return Team(
      id: json?['id']?.toString() ?? '',
      name: json?['name']?.toString() ?? '',
    );
  }
}