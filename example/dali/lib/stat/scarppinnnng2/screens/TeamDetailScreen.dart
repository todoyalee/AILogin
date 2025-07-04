import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:dali/stat/scarppinnnng2/models/SoccerMatch.dart';
import 'package:dali/stat/scarppinnnng2/models/TeamStats.dart';
import 'package:dali/stat/scarppinnnng2/models/player.dart';
import 'package:dali/stat/scarppinnnng2/models/SoccerMatch.dart';
import 'package:dali/stat/scarppinnnng2/services/    api_service.dart';
import 'package:intl/intl.dart';
import 'package:dali/stat/scarppinnnng2/screens/PlayerScreen.dart';
import 'package:dali/stat/scarppinnnng2/screens/one.dart';
import 'package:dali/stat/scarppinnnng2/screens/StatisticsScreen.dart';

class TeamDetailsScreen extends StatefulWidget {
  final String teamId;
  final String teamName;
  final String tournamentId;
  final String sesonId;

  const TeamDetailsScreen({
    Key? key,
    required this.teamId,
    required this.teamName,
    required this.tournamentId,
    required this.sesonId, required String seasonId,
  }) : super(key: key);

  @override
  State<TeamDetailsScreen> createState() => _TeamDetailsScreenState();
}

class _TeamDetailsScreenState extends State<TeamDetailsScreen>
    with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  late TabController _tabController;
  late Future<List<SoccerMatch>> _matchesFuture;
  late Future<List<Player>> _playersFuture;
  late Future<TeamStats> _statsFuture;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _initFutures();
  }

  void _initFutures() {
    _matchesFuture = ApiService().fetchTeamPerformance(widget.teamId);
    _playersFuture = ApiService().fetchTeamPlayers(widget.teamId);
    _statsFuture = ApiService().fetchTeamStats(widget.teamId);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.sports_soccer, color: Colors.white),
            const SizedBox(width: 12),
            Text(
              widget.teamName,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
                shadows: [
                  Shadow(
                    blurRadius: 2.0,
                    color: Colors.black26,
                    offset: Offset(1.0, 1.0),
                     )
                ],
              ),
            ),
          ],
        ),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.yellow[800]!, Colors.yellow[600]!],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicator: BoxDecoration(
            borderRadius: BorderRadius.circular(50),
            color: Colors.white.withOpacity(0.3),
          ),
          indicatorSize: TabBarIndicatorSize.tab,
          indicatorWeight: 4,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold),
          unselectedLabelColor: Colors.white70,
          tabs: [
            const Tab(icon: Icon(Icons.event)), 
            const Tab(icon: Icon(Icons.people)),
            const Tab(icon: Icon(Icons.analytics)),
          ],
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.yellow[50]!,
              Colors.white,
            ],
          ),
        ),
        child: TabBarView(
          controller: _tabController,
          children: [
            _buildPerformanceTab(),
            _buildPlayersTab(),
            _buildStatisticsTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildPerformanceTab() {
    return FutureBuilder<List<SoccerMatch>>(
      future: _matchesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildLoadingIndicator();
        } 
        
        else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return _buildEmptyState('No match history available');
        }

        final matches = snapshot.data!;
        return AnimatedList(
          padding: const EdgeInsets.all(16),
          initialItemCount: matches.length,
          itemBuilder: (context, index, animation) {
            return SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(-1, 0),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: animation,
                curve: Curves.easeOut,
              )),
              child: FadeTransition(
                opacity: animation,
                child: _buildMatchTile(matches[index], matches),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildMatchTile(SoccerMatch match, List<SoccerMatch> allMatches) {
    final isHomeTeam = match.homeTeamId == widget.teamId;
    final opponentName = isHomeTeam ? match.awayTeamName : match.homeTeamName;
    final result = match.getResultForTeam(widget.teamId);

    final teamMatches = allMatches
        .where((m) => m.date != null)
        .toList();
    teamMatches.sort((a, b) => a.date!.compareTo(b.date!));

    List<double> chartPoints = [];
    if (match.date != null) {
      final currentIndex = teamMatches.indexWhere((m) => m.id == match.id);
      if (currentIndex != -1) {
        final startIndex = (currentIndex - 4).clamp(0, currentIndex);
        // Calculate chart points here
      }
    }

    final resultColors = {
      'W': Colors.green,
      'L': Colors.red,
      'D': Colors.orange,
    };
    final resultColor = resultColors[result] ?? Colors.grey;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: const Offset(0, 4),
          )
        ],
        border: Border(
          left: BorderSide(
            color: resultColor,
            width: 4,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            _AnimatedResultIndicator(result: result!, resultColor: resultColor),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isHomeTeam ? 'vs $opponentName' : 'at $opponentName',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.calendar_today, size: 16, color: Colors.grey[700]),
                      const SizedBox(width: 4),
                      Text(
                        match.date != null
                            ? DateFormat('MMM dd, yyyy').format(match.date!)
                            : 'Unknown date',
                        style: TextStyle(color: Colors.grey[700]),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (chartPoints.isNotEmpty && chartPoints.length > 1)
              PerformanceSparkline(
                points: chartPoints,
                lineColor: resultColor,
              )
            else
              Container(
                width: 60,
                height: 30,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.yellow[100],
                ),
                child: const Center(
                  child: Icon(Icons.trending_flat, size: 20, color: Colors.yellow),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayersTab() {
    return FutureBuilder<List<Player>>(
      future: _playersFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildLoadingIndicator();
        }  else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return _buildEmptyState('No players available');
        }

        final players = snapshot.data!;
        int totalForeignPlayers = players[0].foreignPlayers;
        int totalNationalPlayers = players[0].nationalPlayers;

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildPlayerCountCard(
                    'Foreign Players',
                    totalForeignPlayers,
                    Colors.blue[400]!,
                  ),
                  _buildPlayerCountCard(
                    'National Players',
                    totalNationalPlayers,
                    Colors.green[400]!,
                  ),
                ],
              ),
            ),
            Expanded(
              child: GridView.builder(
                // padding: const EdgeInsets.all(1),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 1,
                  childAspectRatio: 1.8,
                ),
                itemCount: players.length,
                itemBuilder: (context, index) {
                  return _buildPlayerCard(players[index]);
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildPlayerCountCard(String title, int count, Color color) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
      width: 150,
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            count.toString(),
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[700],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
Widget _buildPlayerCard(Player player) {
  final age = DateTime.now().difference(player.dateOfBirth).inDays ~/ 365;
  final countryFlag = _getCountryFlagEmoji(player.country.name);

  return 
 Card(
  elevation: 3,
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  margin: const EdgeInsets.symmetric(vertical: 6),
  child: InkWell(
    onTap: () => Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PlayerDetailScreen(playerId: player.id),
      ),
    ),
    borderRadius: BorderRadius.circular(12),
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          // Position badge - more prominent
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.yellow[700]!, Colors.yellow[900]!],
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                player.positionAbbreviation,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          
          const SizedBox(width: 12),
          
          // Player info - denser layout
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  player.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                
                const SizedBox(height: 9),
                
                Wrap(
                  spacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    // Country info
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(countryFlag, style: const TextStyle(fontSize: 16)),
                        const SizedBox(width: 4),
                        Text(
                          player.country.name,
                          style: TextStyle(
                            color: Colors.grey[700],
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8,),
                    
                    // Age with icon
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.cake_outlined, size: 16, color: Colors.yellow[700]),
                        const SizedBox(width: 4),
                        Text(
                          '$age years',
                          style: TextStyle(
                            color: Colors.grey[700],
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Jersey number - more integrated design
          if (player.shirtNumber > 0) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.yellow[50],
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.yellow[200]!),
              ),
              child: Text(
                '${player.shirtNumber}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.yellow[900],
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ],
      ),
    ),
  ),
);
}

String _getCountryFlagEmoji(String countryName) {
  // Map common country names to flag emojis
  final flagMap = {
    'france': '🇫🇷',
    'brazil': '🇧🇷',
    'germany': '🇩🇪',
    'spain': '🇪🇸',
    'england': '🏴󠁧󠁢󠁥󠁮󠁧󠁿',
    'italy': '🇮🇹',
    'argentina': '🇦🇷',
    'portugal': '🇵🇹',
    'netherlands': '🇳🇱',
    'belgium': '🇧🇪',
    'croatia': '🇭🇷',
    'uruguay': '🇺🇾',
    'mexico': '🇲🇽',
    'usa': '🇺🇸',
    'canada': '🇨🇦',
    'japan': '🇯🇵',
    'south korea': '🇰🇷',
    'australia': '🇦🇺',
    'switzerland': '🇨🇭',
    'sweden': '🇸🇪',
    'denmark': '🇩🇰',
    'norway': '🇳🇴',
    'poland': '🇵🇱',
    'russia': '🇷🇺',
    'turkey': '🇹🇷',
    'egypt': '🇪🇬',
    'ghana': '🇬🇭',
    'senegal': '🇸🇳',
    'nigeria': '🇳🇬',
    'cameroon': '🇨🇲',
    'morocco': '🇲🇦',
    'tunisia': '🇹🇳',
    'algeria': '🇩🇿',
  };

  // Try to find a matching flag
  final normalizedCountry = countryName.toLowerCase();
  return flagMap[normalizedCountry] ?? '🏳️'; // Default to flag emoji if not found
}

Widget _buildStatisticsTab() {
  return FutureBuilder<TeamStats>(
    future: _statsFuture,
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return _buildFootballLoadingIndicator();
      }
      //  else if (snapshot.hasError) {
      //   return _buildErrorWidget('Error: ${snapshot.error}');
      // }
       else if (!snapshot.hasData) {
        return _buildEmptyState('No statistics available');
      }

      final stats = snapshot.data!;
      final matchPoints = stats.pointsByMatch.entries.toList()
        ..sort((a, b) => b.key.compareTo(a.key));
      final parsedEntries = matchPoints
          .map((entry) {
            final keyInt = int.tryParse(entry.key);
            if (keyInt == null) return null;
            return MapEntry(keyInt, entry.value);
          })
          .where((entry) => entry != null)
          .cast<MapEntry<int, double>>()
          .toList();

      return CustomScrollView(
        slivers: [
          // Header with animated football
          SliverAppBar(
            expandedHeight: 120,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.yellow[700]!, Colors.yellow[500]!],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: Lottie.asset(
                    'assets/images/t.json',
                    width: 100,
                    height: 100,
                  ),
                ),
              ),
            ),
          ),
          
          // Statistics content
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Performance summary with animation
                SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(-1, 0),
                    end: Offset.zero,
                  ).animate(CurvedAnimation(
                    parent: ModalRoute.of(context)!.animation!,
                    curve: Curves.easeOut,
                  )),
                  child: FadeTransition(
                    opacity: ModalRoute.of(context)!.animation!,
                    child: _buildSummaryCards(stats),
                  ),
                ),
                
                const SizedBox(height: 30),
                
                // Performance points header
                const Center(
                  child: Text(
                    'Performance Points by Match',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                const Center(
                  child: Text(
                    'Recent match performance metrics',
                    style: TextStyle(
                      color: Colors.grey,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                
                // Mini chart visualization
                _buildMiniChart(parsedEntries),
                
                const SizedBox(height: 30),
                
                // Animated buttons
                _buildAnimatedButton(
                  icon: Icons.bar_chart,
                  text: 'View Performance Chart',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PerformanceBarChartScreen(
                          teamId: widget.teamId, teamName: widget.teamName
                          ,
                        ),
                      ),
                    );
                  },
                ),
                
                const SizedBox(height: 15),
                
                _buildAnimatedButton(
                  icon: Icons.pie_chart,
                  text: 'View Detailed Statistics',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => TeamStatisticsScreen(
                          teamId: widget.teamId,
                          tournamentId: widget.tournamentId,
                          seasonId: widget.sesonId,
                          teamName: widget.teamName,
                          sesonId: widget.sesonId,
                        ),
                      ),
                    );
                  },
                ),
              ]),
            ),
          ),
        ],
      );
    },
  );
}

Widget _buildFootballLoadingIndicator() {
  return Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Lottie.asset(
          'images/t.json',
          width: 150,
          height: 150,
        ),
        const SizedBox(height: 20),
        const Text(
          'Analyzing team performance...',
          style: TextStyle(
            fontSize: 18,
            color: Colors.grey,
          ),
        ),
      ],
    ),
  );
}

Widget _buildMiniChart(List<MapEntry<int, double>> matchPoints) {
  if (matchPoints.isEmpty) {
    return Container(
      height: 150,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.yellow[50],
      ),
      child: Center(
        child: Text(
          'No match data available',
          style: TextStyle(color: Colors.grey[600]),
        ),
      ),
    );
  }

  final maxValue = matchPoints.map((e) => e.value).reduce((a, b) => a > b ? a : b);
  final minValue = matchPoints.map((e) => e.value).reduce((a, b) => a < b ? a : b);
  final range = maxValue - minValue;

  return Container(
    height: 150,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(16),
      color: Colors.yellow[50],
      border: Border.all(color: Colors.yellow),
    ),
    padding: const EdgeInsets.all(16),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: matchPoints.map((entry) {
        final heightPercent = (entry.value - minValue) / (range > 0 ? range : 1);
        return _buildAnimatedBar(entry, heightPercent);
      }).toList(),
    ),
  );
}

Widget _buildAnimatedBar(MapEntry<int, double> entry, double heightPercent) {
  return TweenAnimationBuilder<double>(
    duration: const Duration(milliseconds: 800),
    tween: Tween<double>(begin: 0, end: heightPercent),
    curve: Curves.easeOutBack,
    builder: (context, value, child) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            entry.value.toStringAsFixed(1),
            style: const TextStyle(fontSize: 10),
          ),
          const SizedBox(height: 4),
          Container(
            width: 20,
            height: 80 * value,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  _getPointsColor(entry.value).withOpacity(0.8),
                  _getPointsColor(entry.value),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
            ),
          ),
          const SizedBox(height: 4),
          Container(
            width: 26,
            height: 26,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
            child: Center(
              child: Text(
                '${entry.key}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                  color: Colors.yellow[800],
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}

Widget _buildAnimatedButton({required IconData icon, required String text, required VoidCallback onPressed}) {
  return ScaleTransition(
    scale: CurvedAnimation(
      parent: ModalRoute.of(context)!.animation!,
      curve: Curves.elasticOut,
    ),
    child: ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.yellow[700],
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        elevation: 4,
        shadowColor: Colors.yellow[800]!.withOpacity(0.5),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 24),
          const SizedBox(width: 12),
          Text(
            text,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    ),
  );
}

Widget _buildSummaryCards(TeamStats stats) {
  final values = stats.pointsByMatch.values;
  final average = values.isNotEmpty
      ? values.reduce((a, b) => a + b) / values.length
      : 0;
  final wins = values.where((p) => p >= 2).length;
  final draws = values.where((p) => p >= 1 && p < 2).length;
  final losses = values.where((p) => p < 1).length;

  return GridView.count(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    crossAxisCount: 2,
    childAspectRatio: 1.5,
    crossAxisSpacing: 12,
    mainAxisSpacing: 12,
    padding: const EdgeInsets.symmetric(horizontal: 8),
    children: [
      _buildSummaryCard('Wins', wins.toString(), Colors.green, Icons.emoji_events),
      _buildSummaryCard('Draws', draws.toString(), Colors.orange, Icons.handshake),
      _buildSummaryCard('Losses', losses.toString(), Colors.red, Icons.warning),
      _buildSummaryCard('Avg Points', average.toStringAsFixed(1), Colors.yellow[700]!, Icons.trending_up),
    ],
  );
}

Widget _buildSummaryCard(String title, String value, Color color, IconData icon) {
  return TweenAnimationBuilder<double>(
    duration: const Duration(milliseconds: 500),
    tween: Tween<double>(begin: 0, end: 1),
    curve: Curves.easeOutBack,
    builder: (context, scale, child) {
      return Transform.scale(
        scale: scale,
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  color.withOpacity(0.1),
                  color.withOpacity(0.05),
                ],
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color.withOpacity(0.2),
                    ),
                    child: Icon(icon, color: color, size: 24),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[700],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}}

  Widget _buildSummaryCards(TeamStats stats) {
    final values = stats.pointsByMatch.values;
    final average = values.isNotEmpty
        ? values.reduce((a, b) => a + b) / values.length
        : 0;
    final wins = values.where((p) => p >= 2).length;
    final draws = values.where((p) => p >= 1 && p < 2).length;
    final losses = values.where((p) => p < 1).length;

    return Row(
      children: [
        _buildSummaryCard('Wins', wins.toString(), Colors.green[700]!),
        _buildSummaryCard('Draws', draws.toString(), Colors.orange[700]!),
        _buildSummaryCard('Losses', losses.toString(), Colors.red[700]!),
        _buildSummaryCard('Avg', average.toStringAsFixed(1), Colors.yellow[700]!),
      ],
    );
  }

  Widget _buildSummaryCard(String title, String value, Color color) {
    return Expanded(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3), width: 1),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[700],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPerformanceChart(List<MapEntry<int, double>> matchPoints) {
    final maxValue = matchPoints.isNotEmpty
        ? matchPoints.map((e) => e.value).reduce((a, b) => a > b ? a : b)
        : 3.0;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, 3),
          )
        ],
      ),
      child: Column(
        children: [
          Expanded(
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: matchPoints.length,
              itemBuilder: (context, index) {
                final entry = matchPoints[index];
                final heightPercent = entry.value / maxValue;
                return _buildChartBar(entry, heightPercent, index);
              },
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Recent Matches',
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildChartBar(MapEntry<int, double> entry, double heightPercent, int index) {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 800),
      tween: Tween<double>(begin: 0, end: heightPercent),
      curve: Curves.elasticOut,
      builder: (context, value, child) {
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
                height: 150 * value,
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
      },
    );
  }

  Widget _buildLoadingIndicator() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.yellow),
            strokeWidth: 3,
          ),
          const SizedBox(height: 20),
          Text(
            'Loading team data...',
            style: TextStyle(
              color: Colors.grey[700],
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  // Widget _buildErrorWidget(String message) {
  //   return Center(
  //     child: Column(
  //       mainAxisAlignment: MainAxisAlignment.center,
  //       children: [
  //         Icon(Icons.error_outline, size: 48, color: Colors.red[400]),
  //         const SizedBox(height: 20),
  //         Text(
  //           message,
  //           style: TextStyle(
  //             color: Colors.red[400],
  //             fontSize: 16,
  //           ),
  //           textAlign: TextAlign.center,
  //         ),
  //         const SizedBox(height: 20),
  //         ElevatedButton(
  //           onPressed: _initFutures,
  //           style: ElevatedButton.styleFrom(
  //             backgroundColor: Colors.yellow[700],
  //             shape: RoundedRectangleBorder(
  //               borderRadius: BorderRadius.circular(12),
  //             ),
  //             padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
  //           ),
  //           child: const Text('Try Again'),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.info_outline, size: 48, color: Colors.yellow[600]),
          const SizedBox(height: 20),
          Text(
            message,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Color _getPointsColor(double points) {
    if (points >= 2) return Colors.green;
    if (points >= 1) return Colors.lightGreen;
    if (points >= 0) return Colors.orange;
    return Colors.red;
  }


class _AnimatedResultIndicator extends StatefulWidget {
  final String result;
  final Color resultColor;

  const _AnimatedResultIndicator({
    required this.result,
    required this.resultColor,
  });

  @override
  __AnimatedResultIndicatorState createState() =>
      __AnimatedResultIndicatorState();
}

class __AnimatedResultIndicatorState extends State<_AnimatedResultIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.elasticOut,
      ),
    );
    _rotationAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOut,
      ),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: _rotationAnimation,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: widget.resultColor.withOpacity(0.2),
            border: Border.all(color: widget.resultColor, width: 2),
          ),
          alignment: Alignment.center,
          child: Text(
            widget.result,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: widget.resultColor,
              fontSize: 18,
            ),
          ),
        ),
      ),
    );
  }
}

class PerformanceSparkline extends StatelessWidget {
  final List<double> points;
  final Color lineColor;

  const PerformanceSparkline({
    super.key,
    required this.points,
    this.lineColor = Colors.blue,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 30,
      width: 60,
      child: CustomPaint(
        painter: _SparklinePainter(points: points, lineColor: lineColor),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  final List<double> points;
  final Color lineColor;

  _SparklinePainter({required this.points, required this.lineColor});

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;

    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final path = Path();
    final xStep = size.width / (points.length - 1);
    double minVal = points[0];
    double maxVal = points[0];
    for (final point in points) {
      if (point < minVal) minVal = point;
      if (point > maxVal) maxVal = point;
    }
    
    final range = (maxVal - minVal) > 0 ? (maxVal - minVal) : 1;

    for (int i = 0; i < points.length; i++) {
      final x = i * xStep;
      final y = size.height - ((points[i] - minVal) / range) * size.height;

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, paint);

    // Draw last point indicator
    if (points.isNotEmpty) {
      final lastX = (points.length - 1) * xStep;
      final lastY = size.height - ((points.last - minVal) / range) * size.height;
      
      final pointPaint = Paint()
        ..color = lineColor
        ..style = PaintingStyle.fill;
      
      canvas.drawCircle(Offset(lastX, lastY), 3, pointPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}