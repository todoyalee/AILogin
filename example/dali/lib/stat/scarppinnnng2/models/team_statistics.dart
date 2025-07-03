class TeamStatistics {
  final int goals;
  final int penalty;
  final int assists;
  final int redCards;
  final int yellowCards;
  final int shots;
  final int shotsOnTarget;
  final int dribble;
  final int dribbleSucc;
  final int clearances;
  final int blockedShots;
  final int tackles;
  final int passes;
  final int passesAccuracy;
  final int keyPasses;
  final int crosses;
  final int crossesAccuracy;
  final int longBalls;
  final int longBallsAccuracy;
  final int duels;
  final int duelsWon;
  final int fouls;
  final int wasFouled;
  final int goalsAgainst;
  final int interceptions;
  final int offsides;
  final int yellow2redCards;
  final int cornerKicks;
  final int ballPossession;
  final int freekicks;
  final int freekickGoals;
  final int hitWoodwork;
  final int fastbreaks;
  final int fastbreakShots;
  final int fastbreakGoals;
  final int possLosts;
  final int matches;

  TeamStatistics({
    required this.goals,
    required this.penalty,
    required this.assists,
    required this.redCards,
    required this.yellowCards,
    required this.shots,
    required this.shotsOnTarget,
    required this.dribble,
    required this.dribbleSucc,
    required this.clearances,
    required this.blockedShots,
    required this.tackles,
    required this.passes,
    required this.passesAccuracy,
    required this.keyPasses,
    required this.crosses,
    required this.crossesAccuracy,
    required this.longBalls,
    required this.longBallsAccuracy,
    required this.duels,
    required this.duelsWon,
    required this.fouls,
    required this.wasFouled,
    required this.goalsAgainst,
    required this.interceptions,
    required this.offsides,
    required this.yellow2redCards,
    required this.cornerKicks,
    required this.ballPossession,
    required this.freekicks,
    required this.freekickGoals,
    required this.hitWoodwork,
    required this.fastbreaks,
    required this.fastbreakShots,
    required this.fastbreakGoals,
    required this.possLosts,
    required this.matches,
  });

  factory TeamStatistics.fromJson(Map<String, dynamic> json) {
    return TeamStatistics(
      goals: json['goals'] ?? 0,
      penalty: json['penalty'] ?? 0,
      assists: json['assists'] ?? 0,
      redCards: json['redCards'] ?? 0,
      yellowCards: json['yellowCards'] ?? 0,
      shots: json['shots'] ?? 0,
      shotsOnTarget: json['shotsOnTarget'] ?? 0,
      dribble: json['dribble'] ?? 0,
      dribbleSucc: json['dribbleSucc'] ?? 0,
      clearances: json['clearances'] ?? 0,
      blockedShots: json['blockedShots'] ?? 0,
      tackles: json['tackles'] ?? 0,
      passes: json['passes'] ?? 0,
      passesAccuracy: json['passesAccuracy'] ?? 0,
      keyPasses: json['keyPasses'] ?? 0,
      crosses: json['crosses'] ?? 0,
      crossesAccuracy: json['crossesAccuracy'] ?? 0,
      longBalls: json['longBalls'] ?? 0,
      longBallsAccuracy: json['longBallsAccuracy'] ?? 0,
      duels: json['duels'] ?? 0,
      duelsWon: json['duelsWon'] ?? 0,
      fouls: json['fouls'] ?? 0,
      wasFouled: json['wasFouled'] ?? 0,
      goalsAgainst: json['goalsAgainst'] ?? 0,
      interceptions: json['interceptions'] ?? 0,
      offsides: json['offsides'] ?? 0,
      yellow2redCards: json['yellow2redCards'] ?? 0,
      cornerKicks: json['cornerKicks'] ?? 0,
      ballPossession: json['ballPossession'] ?? 0,
      freekicks: json['freekicks'] ?? 0,
      freekickGoals: json['freekickGoals'] ?? 0,
      hitWoodwork: json['hitWoodwork'] ?? 0,
      fastbreaks: json['fastbreaks'] ?? 0,
      fastbreakShots: json['fastbreakShots'] ?? 0,
      fastbreakGoals: json['fastbreakGoals'] ?? 0,
      possLosts: json['possLosts'] ?? 0,
      matches: json['matches'] ?? 0,
    );
  }
}
