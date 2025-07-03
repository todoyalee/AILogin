import 'package:dali/stat/scarppinnnng2/models/TeamOfTheWeek.dart';
import 'package:dali/stat/scarppinnnng2/models/TeamOfTheWeek.dart'; // Import the correct player model

class RoundDetail {
  final String roundId;
  final String roundName;
  final String formation;
  final List<TeamOfWeekPlayer> players; // Use TeamOfWeekPlayer instead of Player
  final int updateTime;

  RoundDetail({
    required this.roundId,
    required this.roundName,
    required this.formation,
    required this.players,
    required this.updateTime,
  });

  factory RoundDetail.fromJson(Map<String, dynamic> json) {
    return RoundDetail(
      roundId: json['id'], // Correct key from API
      roundName: json['roundName'], // Correct key from API
      formation: json['detail']['formation'], // Nested in 'detail'
      players: (json['detail']['players'] as List) // Nested in 'detail'
          .map((playerJson) => TeamOfWeekPlayer.fromJson(playerJson))
          .toList(),
      updateTime: json['update_time'], // Correct key from API
    );
  }
}