// screens/matches_screen.dart
import 'package:flutter/material.dart';
import '../models/match.dart';
import 'package:dali/stat/scarppinnnng2/services/    api_service.dart';

class MatchesScreen extends StatelessWidget {
  final String roundEndpoint;
  final String roundName;

  const MatchesScreen({
    super.key,
    required this.roundEndpoint,
    required this.roundName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(roundName),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue.shade800, Colors.blue.shade600],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: FutureBuilder<List<Match>>(
  future: ApiService().fetchRoundMatches(roundEndpoint) as Future<List<Match>>,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No matches available'));
          }

          final matches = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: matches.length,
            itemBuilder: (context, index) {
              final match = matches[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${match.date.day}/${match.date.month}/${match.date.year}',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(match.homeTeam, style: const TextStyle(fontSize: 16)),
                          Text('${match.homeScore} - ${match.awayScore}', 
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          Text(match.awayTeam, style: const TextStyle(fontSize: 16)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        match.status.toUpperCase(),
                        style: TextStyle(
                          color: match.status == 'ended' ? Colors.green : Colors.orange,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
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