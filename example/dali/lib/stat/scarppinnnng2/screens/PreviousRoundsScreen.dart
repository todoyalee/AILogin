import 'package:flutter/material.dart';
import 'package:dali/stat/scarppinnnng2/models/Match.dart';
import 'package:dali/stat/scarppinnnng2/models/SoccerMatch.dart';
import 'package:dali/stat/scarppinnnng2/screens/RoundMatchesScreen.dart';
import 'package:dali/stat/scarppinnnng2/services/    api_service.dart';
import 'package:dali/stat/scarppinnnng2/models/Round.dart';

class PreviousRoundsScreen extends StatefulWidget {
  final String tournamentId;
  final String seasonId;

  const PreviousRoundsScreen({
    Key? key,
    required this.tournamentId,
    required this.seasonId,
  }) : super(key: key);

  @override
  State<PreviousRoundsScreen> createState() => _PreviousRoundsScreenState();
}
                                                                                                                                                          
class _PreviousRoundsScreenState extends State<PreviousRoundsScreen> {
  late Future<List<Round>> _roundsFuture;

  @override
  void initState() {
    super.initState();
    _roundsFuture = ApiService().fetchPreviousRounds(
      widget.tournamentId,
      widget.seasonId,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Previous Rounds'),
        backgroundColor: Colors.yellow.shade700,
      ),
      body: FutureBuilder<List<Round>>(
        future: _roundsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No rounds available'));
          }

          final rounds = snapshot.data!;
          return ListView.builder(
            itemCount: rounds.length,
            itemBuilder: (context, index) {
              final round = rounds[index];
              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  title: Text(round.name),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => RoundMatchesScreen(
                          tournamentId: widget.tournamentId,
                          seasonId: widget.seasonId,
                          stageId: round.stageId,
                          round: round.name,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}