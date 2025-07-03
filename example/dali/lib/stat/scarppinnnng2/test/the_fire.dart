import 'package:flutter/material.dart';
import 'package:dali/stat/scarppinnnng2/test/service.dart';
import 'package:dali/stat/scarppinnnng2/test/field.dart';
import 'package:dali/stat/scarppinnnng2/test/player_model.dart';


class TheFire extends StatefulWidget {
  @override
  _TheFireState createState() => _TheFireState();
}

class _TheFireState extends State<TheFire> {
  late Future<List<PlayerStat>> _playerStats;

  @override
  void initState() {
    super.initState();
    _playerStats = ApiService.fetchTopPlayers(
      tournamentId: "no03wnpoo2twd8j",
      seasonId: "jz5xx7nod68rbib",
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Top Players")),
      body: FutureBuilder<List<PlayerStat>>(
        future: _playerStats,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text("No data found"));
          }
          return SoccerField(players: snapshot.data!);
        },
      ),
    );
  }
}