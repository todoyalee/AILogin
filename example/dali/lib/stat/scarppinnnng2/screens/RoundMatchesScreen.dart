import 'package:flutter/material.dart';
import 'package:dali/stat/scarppinnnng2/models/Match.dart';
import 'package:dali/stat/scarppinnnng2/services/    api_service.dart';
import 'package:dali/stat/scarppinnnng2/screens/MatchLineupScreen.dart';

class RoundMatchesScreen extends StatefulWidget {
  final String tournamentId;
  final String seasonId;
  final String stageId;
  final String round;

  const RoundMatchesScreen({
    Key? key,
    required this.tournamentId,
    required this.seasonId,
    required this.stageId,
    required this.round,
  }) : super(key: key);

  @override
  State<RoundMatchesScreen> createState() => _RoundMatchesScreenState();
}

class _RoundMatchesScreenState extends State<RoundMatchesScreen> {
  late Future<List<Match>> _matchesFuture;

  // @override
  // void initState() {
  //   super.initState();
  //   _matchesFuture = ApiService().fetchRoundMatches(
  //     widget.tournamentId,
  //     widget.seasonId,
  //     widget.stageId,
  //     widget.round,
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Matches - ${widget.round}'),
        backgroundColor: Colors.yellow.shade700,
      ),
      body: FutureBuilder<List<Match>>(
        future: _matchesFuture,
        builder: (context, snapshot) {
          // Loading/error states similar to PreviousRoundsScreen
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          
          final matches = snapshot.data!;
          return ListView.builder(
            itemCount: matches.length,
            itemBuilder: (context, index) {
              final match = matches[index];
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.sports_soccer),
                  title: Text('${match.homeTeam.name} vs ${match.awayTeam.name}'),
                  subtitle: Text('${match.homeScore.current} - ${match.awayScore.current}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.location_on),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => MatchLineupScreen(match: match),
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}