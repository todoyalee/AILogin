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
    required this.seasonId, required String sesonId, required String teamName,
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
        'wins': const Color(0xFF1A535C),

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
      print('API Status: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final dynamic data = jsonDecode(response.body);
        print('API Response: $data');

        // 1. First try: Direct 'statistics' key
        if (data is Map && data['statistics'] != null) {
          print('Found statistics in root');
          return TeamStatistics.fromJson(data['statistics']);
        }
        
        // 2. Second try: Nested data.statistics
        if (data is Map && data['data'] is Map) {
          final dataMap = data['data'] as Map;
          if (dataMap['statistics'] != null) {
            print('Found statistics in data.statistics');
            return TeamStatistics.fromJson(dataMap['statistics']);
          }
          
          // 3. Third try: Data itself might be the statistics
          if (dataMap.containsKey('goals') || dataMap.containsKey('passes')) {
            print('Data map contains statistics fields');
return TeamStatistics.fromJson(dataMap as Map<String, dynamic>);
          }
        }
        
        // 4. Fourth try: Root level might be the statistics
        if (data is Map && (data.containsKey('goals') || data.containsKey('passes'))) {
          print('Root contains statistics fields');
          return TeamStatistics.fromJson(data as Map<String, dynamic>);
        }
        
        // 5. Fifth try: Array response handling
        if (data is List && data.isNotEmpty && data[0] is Map) {
          print('Found array response, using first element');
          return TeamStatistics.fromJson(data[0]);
        }
        
        print('Unexpected response structure');
        return null;
      } else {
        print('API Error ${response.statusCode}: ${response.body}');
        return null;
      }
    } catch (e) {
      print('Network error: $e');
      return null;
    }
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
          // Loading state
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.blueAccent),
              ),
            );
          }
          
          // Error state
          if (snapshot.hasError) {
            return _buildErrorState(
              'Unexpected Error: ${snapshot.error}',
              context,
            );
          }
          
          // No data state
          final stats = snapshot.data;
          if (stats == null || stats.matches == 0) {
            return _buildErrorState(
              'No statistics available for this team',
              context,
            );
          }
          
          // Success state
          return _buildCharts(stats, context);
        },
      ),
    );
  }

  Widget _buildErrorState(String message, BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.orange[400],
            ),
            const SizedBox(height: 5),
            Text(
              message,
              style: TextStyle(
                fontSize: 18,
                  color: Colors.grey[300],
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 5),
            ElevatedButton.icon(
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue[700],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                setState(() {
                  _statsFuture = fetchTeamStatistics(
                    widget.teamId,
                    widget.seasonId,
                    widget.tournamentId,
                  );
                });
              },
            ),
            const SizedBox(height: 10),
            Text(
              'Team ID: ${widget.teamId}',
              style: TextStyle(color: Colors.grey[500], fontSize: 12),
            ),
            Text(
              'Season ID: ${widget.seasonId}',
              style: TextStyle(color: Colors.grey[500], fontSize: 12),
            ),
            Text(
              'Tournament ID: ${widget.tournamentId}',
              style: TextStyle(color: Colors.grey[500], fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCharts(TeamStatistics stats, BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildChartCard(
            'Goal Distributionn',
            _buildGoalSourcesChart(stats, context),
          ),

                      SizedBox(height: 30,),

          Column(
            children: [
              _buildChartCard(
                'Ball  Posessions',
                _buildPassDistributionChart(stats, context)),
          
            SizedBox(width: 10,height: 30,),
          _buildChartCard(
            'Total Goals',

            _buildDefensiveChart(stats, context)),
            SizedBox(width: 10,height: 30),

            _buildChartCard(
            'Passs',

            _buildDefensiveChart(stats, context)
            ),
            
              ],
          ),
          const SizedBox(height: 30),
          _buildChartCard(
            'Disciplinary Record',
            _buildDisciplineChart(stats, context)),
          const SizedBox(height: 20),
          // _buildChartCard(
          //   'Shots Breakdown',
          //   _buildShotsChart(stats, context)),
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
        padding: const EdgeInsets.all(12.0),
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

  Widget  _buildGoalSourcesChart(TeamStatistics stats, BuildContext context) {
    final totalGoals = stats.goals.toDouble();
    if (totalGoals == 0) {
      return const Padding(
        padding: EdgeInsets.all(20.0),
        child: Text(
          'No goals scored this season',
          style: TextStyle(color: Colors.white),
        ),
      );
    }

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
        // chartValueStyle: TextStyle(color: Colors.white),
        // chartValueBackgroundColor: Colors.transparent,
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
    
    if (stats.passes == 0) {
      return Padding(
        padding: const EdgeInsets.all(12.0),
        child: Text(
      'Poss ${stats.ballPossession}',
          style: const TextStyle(color: Colors.white),
        ),
      );
    }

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
    final totalActions = stats.tackles + stats.interceptions + stats.clearances + stats.blockedShots;
    if (totalActions == 0) {
      return Padding(
        padding: const EdgeInsets.all(12.0),
        child: Text(
          'Total Goal ${stats.goals}',
          style: const TextStyle(color: Colors.white),
        ),
      );
    }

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
        // chartValueStyle: TextStyle(color: Colors.white),
      ),
    );
  }

  Widget _buildDisciplineChart(TeamStatistics stats, BuildContext context) {
    final totalCards = stats.yellowCards + stats.redCards + stats.yellow2redCards;
    if (totalCards == 0) {
      return const Padding(
        padding: EdgeInsets.all(20.0),
        child: Text(
          'No disciplinary records',
          style: TextStyle(color: Colors.white),
        ),
      );
    }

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
        showChartValuesInPercentage: true,
        
        // chartValueStyle: TextStyle(color: Colors.white),
        // chartValueBackgroundColor: Colors.transparent,
    ));
    
  }

  Widget _buildShotsChart(TeamStatistics stats, BuildContext context) {
    if (stats.shots == 0) {
      return const Padding(
        padding: EdgeInsets.all(20.0),
        child: Text(
          'No shot data available',
          style: TextStyle(color: Colors.white),
        ),
      );
    }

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
chartValueStyle: TextStyle(
    color: Colors.white,
    fontSize: 14,
    fontWeight: FontWeight.bold,
    letterSpacing: 3.5,  // Add some spacing between characters
  ),      ),
    );
  }
}