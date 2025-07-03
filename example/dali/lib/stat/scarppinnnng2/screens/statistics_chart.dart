import 'package:flutter/material.dart';
import 'package:pie_chart/pie_chart.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:dali/stat/scarppinnnng2/models/team_statistics.dart';

class TeamStatisticsScreen extends StatefulWidget {
  final String teamId;
  final String tournamentId;
  final String seasonId;

  const TeamStatisticsScreen({
    Key? key,
    required this.teamId,
    required this.tournamentId,
    required this.seasonId,
  }) : super(key: key);

  @override
  _TeamStatisticsScreenState createState() => _TeamStatisticsScreenState();
}

class _TeamStatisticsScreenState extends State<TeamStatisticsScreen> {
  late Future<TeamStatistics?> _statsFuture;
  final Map<String, Color> _colorPalette = {
    'Attack': const Color(0xFFFF6B6B),
    'Defense': const Color(0xFF4ECDC4),
    'Passing': const Color(0xFFFFD166),
    'Set Pieces': const Color(0xFF6A0572),
    'Discipline': const Color(0xFF1A535C),
  };

  @override
  void initState() {
    super.initState();
    _statsFuture = fetchTeamStatistics(
      widget.teamId,
      widget.seasonId,
      widget.tournamentId,
    );
  }

  Future<TeamStatistics?> fetchTeamStatistics(
  String teamId, String seasonId, String tournamentId) async {
  
  final url = Uri.parse(
    'https://api2.uniscore.cc/api/v1/team/$teamId/unique-tournament/$tournamentId/season/$seasonId/statistics/overall',
  );

  try {
    final response = await http.get(url);
    
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      print('API Response: $data'); // Debug print
      
      // Option 1: Check for direct statistics
      if (data['statistics'] != null) {
        return TeamStatistics.fromJson(data['statistics']);
      }
      // Option 2: Check nested data.statistics
      else if (data['data']?['statistics'] != null) {
        return TeamStatistics.fromJson(data['data']['statistics']);
      }
      // Option 3: Try root-level parsing
      else {
        try {
          return TeamStatistics.fromJson(Map<String,dynamic>.from(data));
        } catch (e) {
          print('Root-level parsing failed: $e');
        }
      }
      
      print('Unexpected response structure');
    } else {
      print('API Error ${response.statusCode}: ${response.body}');
    }
  } catch (e) {
    print('Network error: $e');
  }
  
  return null;
}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Team Statistics'),
        backgroundColor: Colors.grey[900],
      ),
      backgroundColor: Colors.grey[850],
      body: FutureBuilder<TeamStatistics?>(
        future: _statsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data == null) {
            return const Center(child: Text('No statistics available'));
          }
          
          final stats = snapshot.data!;
          return _buildCharts(stats, context);
        },
      ),
    );
  }

  Widget _buildCharts(TeamStatistics stats, BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildChartCard(
            'Goal Distribution',
            _buildGoalSourcesChart(stats, context),),
           SizedBox(height: 20),
          _buildChartCard(
            'Passing Accuracy',
            _buildPassDistributionChart(stats, context)),
          const SizedBox(height: 20),
          _buildChartCard(
            'Defensive Actions',
            _buildDefensiveChart(stats, context)),
          const SizedBox(height: 20),
          _buildChartCard(
            'Disciplinary Record',
            _buildDisciplineChart(stats, context)),
          const SizedBox(height: 20),
          _buildChartCard(
            'Shots Breakdown',
            _buildShotsChart(stats, context)),
        ],
      ),
    );
  }

  Widget _buildChartCard(String title, Widget chart) {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20)),
      color: Colors.grey[800],
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 10),
            chart,
          ],
        ),
      ),
   );
  }

  Widget _buildGoalSourcesChart(TeamStatistics stats, BuildContext context) {
    final totalGoals = stats.goals.toDouble();
    final openPlay = (totalGoals - stats.penalty - stats.freekickGoals).clamp(0, double.infinity);
    
    final dataMap = {
      "Open Play": openPlay.toDouble(),
      "Penalty": stats.penalty.toDouble(),
      "Free Kick": stats.freekickGoals.toDouble(),
    };

    return PieChart(
      dataMap: dataMap,
      colorList: [
        _colorPalette['Attack']!.withOpacity(0.9),
        _colorPalette['Set Pieces']!,
        _colorPalette['Set Pieces']!.withGreen(200),
      ],
      chartRadius: MediaQuery.of(context).size.width / 2.5,
      chartType: ChartType.ring,
      ringStrokeWidth: 24,
      animationDuration: const Duration(milliseconds: 1000),
      legendOptions: const LegendOptions(
        showLegends: true,
        legendTextStyle: TextStyle(color: Colors.white),
      ),
      chartValuesOptions: const ChartValuesOptions(
        showChartValues: true,
        showChartValuesInPercentage: true,
        chartValueStyle: TextStyle(color: Colors.white),
        chartValueBackgroundColor: Colors.transparent,
      ),
      gradientList: [
        [Colors.orange, Colors.deepOrange],
        [Colors.purple, Colors.deepPurple],
        [Colors.blue, Colors.blue.shade800],
      ],
      baseChartColor: Colors.grey[300]!,
    );
  }

  Widget _buildPassDistributionChart(TeamStatistics stats, BuildContext context) {
    final accurate = stats.passesAccuracy.toDouble();
    final inaccurate = 100 - accurate;
    
    final dataMap = {
      "Accurate": accurate,
      "Inaccurate": inaccurate,
    };

    return PieChart(
      dataMap: dataMap,
      colorList: [
        Colors.green.shade400,
        Colors.red.shade400,
      ],
      chartRadius: MediaQuery.of(context).size.width / 3,
      animationDuration: const Duration(milliseconds: 1200),
      chartType: ChartType.disc,
      legendOptions: const LegendOptions(
        showLegends: true,
        legendTextStyle: TextStyle(color: Colors.white),
      ),
      chartValuesOptions: const ChartValuesOptions(
        showChartValues: true,
        showChartValuesInPercentage: true,
        chartValueStyle: TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildDefensiveChart(TeamStatistics stats, BuildContext context) {
    final dataMap = {
      "Tackles": stats.tackles.toDouble(),
      "Interceptions": stats.interceptions.toDouble(),
      "Clearances": stats.clearances.toDouble(),
      "Blocks": stats.blockedShots.toDouble(),
    };

    return PieChart(
      dataMap: dataMap,
      colorList: [
        _colorPalette['Defense']!,
        _colorPalette['Defense']!.withGreen(180),
        _colorPalette['Defense']!.withBlue(200),
        _colorPalette['Defense']!.withRed(150),
      ],
      chartRadius: MediaQuery.of(context).size.width / 2.2,
      animationDuration: const Duration(milliseconds: 1500),
      chartType: ChartType.ring,
      ringStrokeWidth: 20,
      legendOptions: const LegendOptions(
        showLegends: true,
        legendPosition: LegendPosition.bottom,
        legendTextStyle: TextStyle(color: Colors.white),
      ),
      chartValuesOptions: const ChartValuesOptions(
        showChartValues: true,
        chartValueStyle: TextStyle(color: Colors.white),
      ),
    );
  }

  Widget _buildDisciplineChart(TeamStatistics stats, BuildContext context) {
    final dataMap = {
      "Yellow Cards": stats.yellowCards.toDouble(),
      "Red Cards": stats.redCards.toDouble(),
      "2nd Yellows": stats.yellow2redCards.toDouble(),
    };

    return PieChart(
      dataMap: dataMap,
      colorList: [
        Colors.yellow.shade700,
        Colors.red,
        Colors.orange,
      ],
      chartRadius: MediaQuery.of(context).size.width / 3.2,
      chartType: ChartType.ring,
      ringStrokeWidth: 18,
      animationDuration: const Duration(milliseconds: 800),
      legendOptions: const LegendOptions(
        showLegends: true,
        legendTextStyle: TextStyle(color: Colors.white),
      ),
      chartValuesOptions: const ChartValuesOptions(
        showChartValues: true,
        chartValueStyle: TextStyle(color: Colors.white),
      ),
    );
  }

  Widget _buildShotsChart(TeamStatistics stats, BuildContext context) {
    final onTarget = stats.shotsOnTarget.toDouble();
    final offTarget = (stats.shots - stats.shotsOnTarget).clamp(0, double.infinity);
    
    final dataMap = {
      "On Target": onTarget.toDouble(),
      "Off Target": offTarget.toDouble(),
      "Woodwork": stats.hitWoodwork.toDouble(),
    };

    return PieChart(
      dataMap: dataMap,
      colorList: [
        Colors.green.shade600,
        Colors.red.shade600,
        Colors.amber.shade700,
      ],
      chartRadius: MediaQuery.of(context).size.width / 2.8,
      animationDuration: const Duration(milliseconds: 900),
      chartType: ChartType.ring,
      ringStrokeWidth: 22,
      legendOptions: const LegendOptions(
        showLegends: true,
        legendTextStyle: TextStyle(color: Colors.white),
      ),
      chartValuesOptions: const ChartValuesOptions(
        showChartValues: true,
        chartValueStyle: TextStyle(color: Colors.white),
      ),
    );
  }
}

