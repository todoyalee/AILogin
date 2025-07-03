class Tournament {
  final String id;
  final String name;
  final String? slug;
  final String? seasonId;
  final int totalEvents;

  Tournament({
    required this.id,
    required this.name,
    this.slug,
    this.seasonId,
    required this.totalEvents,
  });

  factory Tournament.fromJson(Map<String, dynamic> json) {
    return Tournament(
      id: json['id'] ?? '',
      name: json['name'] ?? 'Unknown Tournament',
      slug: json['slug'],
      seasonId: json['season_id'],
      totalEvents: json['totalEvents'] ?? 0,
    );
  }
}