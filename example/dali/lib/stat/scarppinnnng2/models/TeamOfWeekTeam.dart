class TeamOfWeekTeam {
  final String teamId;
  final String teamName;
  final double rating;
  final String? imageUrl;

  TeamOfWeekTeam({
    required this.teamId,
    required this.teamName,
    required this.rating,
    this.imageUrl,
  });

  factory TeamOfWeekTeam.fromJson(Map<String, dynamic> json) {
    return TeamOfWeekTeam(
      teamId: json['team']['id'],
      teamName: json['team']['name'],
      rating: (json['rating'] as num).toDouble(),
      imageUrl: json['team']['imageUrl'],
    );
  }
}