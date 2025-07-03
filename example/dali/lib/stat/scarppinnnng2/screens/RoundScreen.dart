// screens/rounds_screen.dart
import 'package:flutter/material.dart';
import 'package:dali/stat/scarppinnnng2/models/Round.dart';
import 'package:dali/stat/scarppinnnng2/services/    api_service.dart';

class RoundsScreen extends StatefulWidget {
  final String tournamentId;
  final String seasonId;

  const RoundsScreen({
    Key? key,
    required this.tournamentId,
    required this.seasonId,
  }) : super(key: key);

  @override
  State<RoundsScreen> createState() => _RoundsScreenState();
}

class _RoundsScreenState extends State<RoundsScreen> {
  late Future<List<Round>> _roundsFuture;

@override
void initState() {
  super.initState();
  _roundsFuture = ApiService.fetchRounds(widget.tournamentId, widget.seasonId);
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rounds')),
      body: FutureBuilder<List<Round>>(
        future: _roundsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No rounds found.'));
          }

          final rounds = snapshot.data!;
          return ListView.builder(
            itemCount: rounds.length,
            itemBuilder: (context, index) {
              final round = rounds[index];
              return ListTile(
                title: Text(round.name),
                subtitle: Text('From ${round.name} to ${round.name}'),
              );
            },
          );
        },
      ),
    );
  }
}
