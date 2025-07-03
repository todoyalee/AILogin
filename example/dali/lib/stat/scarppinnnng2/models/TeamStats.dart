
class TeamStats {
    final Map<String, double> pointsByMatch;

    TeamStats({required this.pointsByMatch});

    factory TeamStats.fromJson(Map<String, dynamic> json) {
      final pointsData = json['points'] as Map<String, dynamic>? ?? {};
      final points = pointsData.map((key, value) {
        return MapEntry(key, (value as num).toDouble());
      });
      
      return TeamStats(pointsByMatch: points);
    }
  }