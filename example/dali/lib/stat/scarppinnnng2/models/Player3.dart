// Create a new Player model
class Player3 {
  final String id;
  final String name;
  final String shortName;
  final String teamId;
  final double rating;
  final String position;
  final int jerseyNumber;

  Player3({
    required this.id,
    required this.name,
    required this.shortName,
    required this.teamId,
    required this.rating,
    required this.position,
    required this.jerseyNumber,
  });

  factory Player3.fromJson(Map<String, dynamic> json) {
    return Player3(
      id: json['player']['id'] ?? '',
      name: json['player']['name'] ?? '',
      shortName: json['player']['shortName'] ?? '',
      teamId: json['team']['id'] ?? '',
      rating: (json['stat'] ?? 0.0).toDouble(),
      position: _determinePosition(json), // Custom logic
      jerseyNumber: _parseJerseyNumber(json), // Custom logic
    );
  }

  static String _determinePosition(Map<String, dynamic> json) {
    // Implement position determination logic based on your data
    // This is a placeholder - you'll need to map based on actual data
    final rating = (json['stat'] ?? 0.0).toDouble();
    if (rating > 7.5) return 'FWD';
    if (rating > 7.0) return 'MID';
    return 'DEF';
  }

  static int _parseJerseyNumber(Map<String, dynamic> json) {
    // Parse jersey number from player data
    // This is a placeholder - you'll need to extract from actual data
    final name = json['player']['name'] ?? '';
    if (name.contains('Messi')) return 10;
    return int.tryParse(name.substring(0, 2)) ?? 99;
  }
}