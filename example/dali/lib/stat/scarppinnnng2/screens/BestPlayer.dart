import 'package:flutter/material.dart';
import '../models/player.dart';
import '../services/    api_service.dart';
import 'package:intl/intl.dart';

class TeamPlayersScreen extends StatefulWidget {
  final String teamId;

  const TeamPlayersScreen({super.key, required this.teamId});

  @override
  State<TeamPlayersScreen> createState() => _TeamPlayersScreenState();
}

class _TeamPlayersScreenState extends State<TeamPlayersScreen> {
  late Future<List<Player>> _futurePlayers;

  @override
  void initState() {
    super.initState();
    _futurePlayers = ApiService().fetchPlayers(widget.teamId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Team Players"),
        backgroundColor: Colors.deepPurple,
      ),
      body: FutureBuilder<List<Player>>(
        future: _futurePlayers,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Failed to load players"));
          }

          final players = snapshot.data!;

          return ListView.separated(
            itemCount: players.length,
            padding: const EdgeInsets.all(12),
            separatorBuilder: (_, __) => const Divider(),
            itemBuilder: (context, index) {
              final player = players[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.deepPurple,
                  child: Text(
                    player.shirtNumber.toString(),
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                title: Text(player.name),
                subtitle: Text(
                  '${player.country ?? 'Unknown Country'} • ${player.position} • ${player.dateOfBirth != null ? DateFormat('yyyy-MM-dd').format(player.dateOfBirth!) : 'N/A'}',
                ),
              );
            },
          );
        },
      ),
    );
  }
}
