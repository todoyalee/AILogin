// screens/team_performance_screen.dart
import 'package:flutter/material.dart';
import 'package:dali/stat/scarppinnnng2/models/match.dart';
import 'package:dali/stat/scarppinnnng2/services/    api_service.dart';
import 'package:intl/intl.dart';

class TeamPerformanceScreen extends StatefulWidget {
  final String teamId;
  final String teamName;

  const TeamPerformanceScreen({
    Key? key,
    required this.teamId,
    required this.teamName,
  }) : super(key: key);

  @override
  State<TeamPerformanceScreen> createState() => _TeamPerformanceScreenState();
}

class _TeamPerformanceScreenState extends State<TeamPerformanceScreen> {
  late Future<List<Match>> _matchesFuture;

  @override
  void initState() {
    super.initState();
    _matchesFuture = ApiService().fetchTeamPerformance(widget.teamId) as Future<List<Match>>;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.teamName} Performance'),
      ),
      body: FutureBuilder<List<Match>>(
        future: _matchesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No match history available'));
          }

          final matches = snapshot.data!;
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: matches.length,
            separatorBuilder: (context, index) => const Divider(height: 16),
            itemBuilder: (context, index) {
              final match = matches[index];
              final isHomeTeam = match.homeTeam.id == widget.teamId;
              final opponent = isHomeTeam ? match.awayTeam : match.homeTeam;
              final result = match.getResultForTeam(widget.teamId);
              
              return _buildMatchTile(match, opponent, result, isHomeTeam);
            },
          );
        },
      ),
    );
  }

  Widget _buildMatchTile(Match match, Team opponent, String result, bool isHome) {
    Color resultColor = Colors.grey;
    if (result == 'W') resultColor = Colors.green;
    if (result == 'L') resultColor = Colors.red;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: resultColor.withOpacity(0.2),
              border: Border.all(color: resultColor),
            ),
            alignment: Alignment.center,
            child: Text(
              result,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: resultColor,
                fontSize: 16,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isHome ? 'vs ${opponent.shortName}' : 'at ${opponent.shortName}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${match.homeTeam.shortName} vs ${match.awayTeam.shortName}',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _buildMatchResult(match),
        ],
      ),
    );
  }

  Widget _buildMatchResult(Match match) {
    String homeResult = '';
    String awayResult = '';
    
    if (match.winnerCode != null) {
      switch (match.winnerCode) {
        case 1:
          homeResult = 'W';
          awayResult = 'L';
          break;
        case 2:
          homeResult = 'L';
          awayResult = 'W';
          break;
        case 3:
          homeResult = 'D';
          awayResult = 'D';
          break;
      }
    }
    
    return Column(
      children: [
        Text(
          homeResult,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: homeResult == 'W' 
              ? Colors.green 
              : homeResult == 'L' 
                ? Colors.red 
                : Colors.grey,
          ),
        ),
        const Text('-', style: TextStyle(color: Colors.grey)),
        Text(
          awayResult,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: awayResult == 'W' 
              ? Colors.green 
              : awayResult == 'L' 
                ? Colors.red 
                : Colors.grey,
          ),
        ),
      ],
    );
  }
}