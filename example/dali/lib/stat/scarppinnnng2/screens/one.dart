import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:dali/stat/scarppinnnng2/services/    api_service.dart';
import 'package:dali/stat/scarppinnnng2/models/SoccerMatch.dart';

class PerformanceBarChartScreen extends StatefulWidget {
  final String teamId;
  final String teamName;

  const PerformanceBarChartScreen({
    super.key,
    required this.teamId,
    required this.teamName,
  });

  @override
  State<PerformanceBarChartScreen> createState() => _PerformanceBarChartScreenState();
}

class _PerformanceBarChartScreenState extends State<PerformanceBarChartScreen> {
  late Future<List<SoccerMatch>> _matchesFuture;
  int? _touchedIndex;

  @override
  void initState() {
    super.initState();
    _matchesFuture = ApiService().fetchTeamPerformance(widget.teamId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "${widget.teamName} Performance",
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.amber[800],
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF2D1B00),  // Dark amber
              Color(0xFF4E3000),  // Medium amber
            ],
          ),
        ),
        child: FutureBuilder<List<SoccerMatch>>(
          future: _matchesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.amber)),
                );
            }
            
            if (snapshot.hasError) {
              return _buildErrorState(snapshot.error.toString());
            }
            
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return _buildEmptyState();
            }

            final matches = snapshot.data!;
            return _buildPerformanceChart(matches);
          },
        ),
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.amber),
            const SizedBox(height: 20),
            Text(
              "Couldn't load performance data",
              style: TextStyle(
                fontSize: 16,
                color: Colors.amber[100],
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              error,
              style: TextStyle(color: Colors.amber[200], fontSize: 12),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => setState(() {
                _matchesFuture = ApiService().fetchTeamPerformance(widget.teamId);
              }),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber[700],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: const Text('TRY AGAIN'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.sports_soccer, size: 80, color: Colors.amber[200]),
          const SizedBox(height: 20),
          Text(
            'No performance data available',
            style: TextStyle(
              fontSize: 16,
              color: Colors.amber[100],
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Check back after upcoming matches',
            style: TextStyle(color: Colors.amber[200], fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceChart(List<SoccerMatch> matches) {
    final minY = matches.map((m) => m.performancePoints ?? 0).reduce((a, b) => a < b ? a : b) - 1;
    final maxY = matches.map((m) => m.performancePoints ?? 0).reduce((a, b) => a > b ? a : b) + 1;
    
    // Calculate average performance
    final average = matches.map((m) => m.performancePoints ?? 0).reduce((a, b) => a + b) / matches.length;

    return Column(
      children: [
        // Performance summary
        Container(
          padding: const EdgeInsets.all(16),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.2),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.amber[800]!.withOpacity(0.5)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildPerformanceStat('Matches', matches.length.toString(), Icons.sports_soccer),
              _buildPerformanceStat('Avg Rating', average.toStringAsFixed(1), Icons.star),
              _buildPerformanceStat('Best', maxY.toStringAsFixed(1), Icons.emoji_events),
            ],
          ),
        ),
        
        // Bar Chart
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceBetween,
                maxY: maxY,
                minY: minY,
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    // tooltipBgColor: Colors.black.withOpacity(0.8),
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final match = matches[groupIndex];
                      return BarTooltipItem(
                        'Match ${groupIndex + 1}\n${match.homeTeamName} vs ${match.awayTeamName}\nRating: ${rod.toY.toStringAsFixed(1)}',
                        const TextStyle(color: Colors.white, fontSize: 12),
                      );
                    },
                  ),
                  touchCallback: (FlTouchEvent event, response) {
                    if (response == null || response.spot == null) {
                      setState(() => _touchedIndex = null);
                      return;
                    }
                    setState(() => _touchedIndex = response.spot!.touchedBarGroupIndex);
                  },
                ),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            'M${value.toInt() + 1}',
                            style: TextStyle(
                              color: Colors.amber[200],
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        );
                      },
                      reservedSize: 30,
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          value.toStringAsFixed(0),
                          style: TextStyle(
                            color: Colors.amber[200],
                            fontSize: 10,
                          ),
                        );
                      },
                    ),
                  ),
                  rightTitles: const AxisTitles(),
                  topTitles: const AxisTitles(),
                ),
                borderData: FlBorderData(
                  show: true,
                  border: Border.all(color: Colors.amber[800]!.withOpacity(0.5), width: 0.5),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 1,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: Colors.amber[800]!.withOpacity(0.3),
                    strokeWidth: 0.5,
                  ),
                ),
                barGroups: List.generate(matches.length, (i) {
                  final m = matches[i];
                  final y = m.performancePoints ?? 0.0;
                  
                  // Determine bar color based on performance
                  Color barColor;
                  if (y >= 8) {
                    barColor = Colors.amber[700]!;
                  } else if (y >= 6) {
                    barColor = Colors.amber[600]!;
                  } else if (y >= 4) {
                    barColor = Colors.amber[400]!;
                  } else {
                    barColor = Colors.amber[300]!;
                  }
                  
                  // Highlight touched bar
                  final isTouched = i == _touchedIndex;
                  
                  return BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: y,
                        width: 16,
                        color: isTouched ? Colors.white : barColor,
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(4),
                          topRight: const Radius.circular(4),
                          bottomLeft: Radius.circular(y < 0 ? 4 : 0),
                          bottomRight: Radius.circular(y < 0 ? 4 : 0),
                        ),
                        backDrawRodData: BackgroundBarChartRodData(
                          show: true,
                          toY: maxY,
                          color: Colors.amber[900]!.withOpacity(0.3),
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ),
        
        // Performance Legend
        Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildLegendItem(Colors.amber[700]!, 'Excellent (8+)'),
              _buildLegendItem(Colors.amber[600]!, 'Good (6-7.9)'),
              _buildLegendItem(Colors.amber[400]!, 'Average (4-5.9)'),
              _buildLegendItem(Colors.amber[300]!, 'Developing (<4)'),
            ],
          ),
        ),
        
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildPerformanceStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.amber[200], size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.amber[100],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.amber[200],
          ),
        ),
      ],
    );
  }

  Widget _buildLegendItem(Color color, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            fontSize: 10,
            color: Colors.amber[200],
          ),
        ),
      ],
    );
  }
}