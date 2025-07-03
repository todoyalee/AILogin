    import 'dart:math';

import 'package:flutter/material.dart';
        import 'package:dali/stat/scarppinnnng2/models/TeamStats.dart';

    import 'package:dali/stat/scarppinnnng2/models/player.dart';
    import 'package:dali/stat/scarppinnnng2/models/SoccerMatch.dart';
    import 'package:dali/stat/scarppinnnng2/services/    api_service.dart';

    import 'package:intl/intl.dart';
    import 'package:dali/stat/scarppinnnng2/screens/PlayerScreen.dart';// 1. Create a Stateful Widget to manage API data
class PerformanceChart extends StatefulWidget {
  final String teamId;

  const PerformanceChart({super.key, required this.teamId});

  @override
  State<PerformanceChart> createState() => _PerformanceChartState();
}

class _PerformanceChartState extends State<PerformanceChart> {
  late Future<List<SoccerMatch>> _matchesFuture;

  @override
  void initState() {
    super.initState();
    _matchesFuture   = ApiService().fetchTeamPerformance(widget.teamId);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<SoccerMatch>>(
      future: _matchesFuture,
      builder: (context, snapshot) {
        // Handle loading state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        // Handle error state
        if (snapshot.hasError) {
          return Text('Error: ${snapshot.error}');
        }

        // Handle empty data
        final matches = snapshot.data ?? [];
        if (matches.isEmpty) {
          return const Text('No match data available');
        }

        // 2. Convert API data to chart points
        final matchPoints = matches.asMap().entries.map((entry) {
          final index = entry.key;
          final match = entry.value;
          
          // Extract performance rating - adjust this based on your actual API response
          final rating = match.performancePoints; 
          
          return MapEntry(index, rating);
        }).toList();

        return _buildPerformanceChart(matchPoints.cast<SoccerMatch>());
      },
    );
  }

  Widget _buildPerformanceChart(List<SoccerMatch> matches) {
  // Filter out matches without points and create chart data
  final matchPoints = matches
      .where((match) => match.performancePoints != null)
      .toList()
      .asMap()
      .entries
      .map((entry) => MapEntry(entry.key, entry.value.performancePoints!))
      .toList();

  if (matchPoints.isEmpty) {
    return Center(child: Text("No performance data available"));
  }

  final maxValue = matchPoints.map((e) => e.value).reduce(max);
  final effectiveMaxValue = maxValue > 0 ? maxValue : 1.0;

  return Container(
    // ... rest of your container code
    child: ListView.builder(
      scrollDirection: Axis.horizontal,
      itemCount: matchPoints.length,
      itemBuilder: (context, index) {
        final entry = matchPoints[index];
        final heightPercent = entry.value / effectiveMaxValue;
        return _buildChartBar(entry, heightPercent, index);
      },
    ),
    // ...
  );
}

  // Your existing bar implementation
  // Use entry.value for the performance points
}

  Widget _buildChartBar(MapEntry<int, double> entry, double heightPercent, int index) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            entry.value.toStringAsFixed(1),
            style: const TextStyle(fontSize: 12),
          ),
          const SizedBox(height: 4),
          Container(
            width: 24,
            height: 150 * heightPercent,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  _getPointsColor(entry.value).withOpacity(0.8),
                  _getPointsColor(entry.value),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.yellow[50],
            ),
            child: Center(
              child: Text(
                '${index + 1}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getPointsColor(double points) {
    // Customize based on your rating system
    if (points >= 2.5) return Colors.green;
    if (points >= 1.5) return Colors.orange;
    return Colors.red;
  }


// 4. Usage in your UI:
// PerformanceChart(teamId: 'your_team_id')