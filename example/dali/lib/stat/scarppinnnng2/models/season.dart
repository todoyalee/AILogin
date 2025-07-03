class Season {
  final String id;
  final String year;
  final bool hasPlayerStats;
  final bool hasTeamStats;
  final bool hasTable;
  final bool hasBracket;

  Season({
    required this.id,
    required this.year,
    required this.hasPlayerStats,
    required this.hasTeamStats,
    required this.hasTable,
    required this.hasBracket,
  });

  factory Season.fromJson(Map<String, dynamic> json) {
    return Season(
      id: json['id'] ?? '',
      year: json['year'] ?? 'Unknown Year',
      hasPlayerStats: json['hasPlayerStats'] ?? false,
      hasTeamStats: json['hasTeamStats'] ?? false,
      hasTable: json['hasTable'] ?? false,
      hasBracket: json['hasBracket'] ?? false,
    );
  }
}