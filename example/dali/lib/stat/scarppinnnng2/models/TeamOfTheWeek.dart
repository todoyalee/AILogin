// team_of_week_player.dart
class TeamOfWeekPlayer {
  final String playerId;
  final String playerName;
  final double rating;
  final String teamId;
    final String? imageUrl;
    final String position;
  final int jerseyNumber;// Add this field for player images


  TeamOfWeekPlayer({
    required this.playerId,
    required this.playerName,
    required this.rating,
    required this.teamId,
    this.imageUrl,
    required this.position,
    required this.jerseyNumber,
  });

  factory TeamOfWeekPlayer.fromJson(Map<String, dynamic> json) {
    return TeamOfWeekPlayer(
      playerId: json['player']['id'],
      playerName: json['player']['name'],
      rating: (json['rating'] as num).toDouble(),
      teamId: json['team']['id'],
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