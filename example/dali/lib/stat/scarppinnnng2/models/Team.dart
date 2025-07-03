class Team {


  final String id;
  final String name;
  final String? shortName;
  final String? logoUrl;
  final String? slug;

  Team({
    required this.id,
    required this.name,
    this.shortName,
    this.logoUrl,
    this.slug,
  });

  factory Team.fromJson(Map<String, dynamic> json) {
    return Team(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      shortName: json['shortName'] as String? ?? json['name'],
      logoUrl: json['logo'] as String?,
      slug: json['slug'] as String?,
    );
  }

  // Helper to get display name
  String get displayName => shortName ?? name;
}