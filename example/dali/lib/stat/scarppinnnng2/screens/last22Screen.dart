import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as client;
import 'package:dali/stat/scarppinnnng2/services/    api_service.dart';
import 'package:dali/stat/scarppinnnng2/models/player.dart';

class TeamLineupScreen extends StatefulWidget {
  final String tournamentId;
  final String seasonId;
  final String homeTeamId;
  final String awayTeamId;

  const TeamLineupScreen({
    required this.tournamentId,
    required this.seasonId,
    required this.homeTeamId,
    required this.awayTeamId,
  });

  @override
  _TeamLineupScreenState createState() => _TeamLineupScreenState();
}

class _TeamLineupScreenState extends State<TeamLineupScreen> {
  late final ApiService _apiService;
  List<Player> _homePlayers = [];
  List<Player> _awayPlayers = [];
  Map<String, String> _teamNames = {};
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _apiService = ApiService();
    _loadPlayers();
  }

  Future<void> _loadPlayers() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final teamNames = await _apiService.fetchTeamNames(
        widget.tournamentId,
        widget.seasonId,
      );

      // Get team names
      final homeTeamName = teamNames[widget.homeTeamId] ?? "Home Team";
      final awayTeamName = teamNames[widget.awayTeamId] ?? "Away Team";

      // Fetch players with team names
      final homePlayers = await _apiService.fetchAllPlayers(
        widget.tournamentId,
        widget.seasonId,
        widget.homeTeamId,
      ).then((players) => players.map((p) => p.copyWith(teamName: homeTeamName)).toList());
      
      final awayPlayers = await _apiService.fetchAllPlayers(
        widget.tournamentId,
        widget.seasonId,
        widget.awayTeamId,
      ).then((players) => players.map((p) => p.copyWith(teamName: awayTeamName)).toList());
      
      // Enrich with stats
      final playerStatsMap = await _apiService.fetchPlayerStats(
        widget.tournamentId,
        widget.seasonId,
      );
      
      final enrichedHomePlayers = homePlayers.map((player) {
        final stats = playerStatsMap[player.id];
        return player.copyWith(
          matchCount: stats?.matchCount ?? player.matchCount,
          goals: stats?.goals ?? player.goals,
        );
      }).toList();
      
      final enrichedAwayPlayers = awayPlayers.map((player) {
        final stats = playerStatsMap[player.id];
        return player.copyWith(
          matchCount: stats?.matchCount ?? player.matchCount,
          goals: stats?.goals ?? player.goals,
        );
      }).toList();

      setState(() {
        _teamNames = teamNames;
        _homePlayers = enrichedHomePlayers.take(11).toList();
        _awayPlayers = enrichedAwayPlayers.take(11).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Failed to load players: ${e.toString().replaceAll('Exception: ', '')}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Match Lineup',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.green[800],
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.yellow),
            onPressed: _loadPlayers,
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0D3B2A), Color(0xFF1A5D3E)],
          ),
        ),
        child: _isLoading
            ? const Center(child: FootballLoader(size: 50))
            : _errorMessage != null
                ? Center(
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(color: Colors.yellow),
                    ),
                  )
                : _buildPitchView(),
      ),
    );
  }

  Widget _buildPitchView() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildTeamHeader(_homePlayers.isNotEmpty ? _homePlayers.first.teamName : "Home", true),
              _buildTeamHeader(_awayPlayers.isNotEmpty ? _awayPlayers.first.teamName : "Away", false),
            ],
          ),
        ),
        
        Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF2E8B57),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.5), width: 2),
            ),
            child: Stack(
              children: [
                _buildPitchMarkings(),
                ..._buildPlayerPositions(_homePlayers, isHomeTeam: true),
                ..._buildPlayerPositions(_awayPlayers, isHomeTeam: false),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTeamHeader(String teamName, bool isHome) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.green[700],
            border: Border.all(color: Colors.yellow, width: 2),
          ),
          child: Center(
            child: Text(
              _getTeamAbbreviation(teamName),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.yellow[300],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          teamName,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  String _getTeamAbbreviation(String teamName) {
    final words = teamName.split(' ');
    if (words.length >= 2) {
      return '${words[0][0]}${words[1][0]}';
    } else if (teamName.length >= 2) {
      return teamName.substring(0, 2).toUpperCase();
    }
    return 'TM';
  }

  Widget _buildPitchMarkings() {
    return Column(
      children: [
        Center(
          child: Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withOpacity(0.5), width: 2),
            ),
          ),
        ),
        Container(
          height: 2,
          color: Colors.white.withOpacity(0.5),
          margin: const EdgeInsets.symmetric(vertical: 16),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            width: 200,
            height: 80,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white.withOpacity(0.5), width: 2),
            ),
          ),
        ),
        Align(
          alignment: Alignment.topCenter,
          child: Container(
            width: 200,
            height: 80,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white.withOpacity(0.5), width: 2),
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildPlayerPositions(List<Player> players, {required bool isHomeTeam}) {
    final positions = isHomeTeam
        ? [
            const Alignment(0, 0.9),
            const Alignment(-0.6, 0.7), const Alignment(-0.2, 0.7), 
            const Alignment(0.2, 0.7), const Alignment(0.6, 0.7),
            const Alignment(-0.6, 0.5), const Alignment(-0.2, 0.5),
            const Alignment(0.2, 0.5), const Alignment(0.6, 0.5),
            const Alignment(-0.3, 0.3), const Alignment(0.3, 0.3),
          ]
        : [
            const Alignment(0, -0.9),
            const Alignment(-0.6, -0.7), const Alignment(-0.2, -0.7), 
            const Alignment(0.2, -0.7), const Alignment(0.6, -0.7),
            const Alignment(-0.6, -0.5), const Alignment(-0.2, -0.5),
            const Alignment(0.2, -0.5), const Alignment(0.6, -0.5),
            const Alignment(-0.3, -0.3), const Alignment(0.3, -0.3),
          ];

    return List.generate(players.length, (index) {
      if (index >= positions.length) return Container();
      
      return Align(
        alignment: positions[index],
        child: _buildPlayerCard(players[index], isHomeTeam, index),
      );
    });
  }

  Widget _buildPlayerCard(Player player, bool isHomeTeam, int positionNumber) {
    return Tooltip(
      message: "${player.name}\nRating: ${player.rating.toStringAsFixed(1)}",
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isHomeTeam ? Colors.blue[800] : Colors.red[800],
          border: Border.all(color: Colors.yellow, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.5),
              blurRadius: 4,
              offset: const Offset(0, 2),
            )
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              positionNumber == 0 ? 'GK' : '${positionNumber}',
              style: TextStyle(
                fontSize: 10,
                color: Colors.yellow[300],
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              _getPlayerInitials(player.name),
              style: const TextStyle(
                fontSize: 12,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getPlayerInitials(String fullName) {
    final names = fullName.split(' ');
    if (names.length >= 2) {
      return '${names[0][0]}${names[1][0]}';
    } else if (fullName.isNotEmpty) {
      return fullName.substring(0, 2).toUpperCase();
    }
    return '??';
  }
}

class FootballLoader extends StatefulWidget {
  final double size;

  const FootballLoader({Key? key, this.size = 24.0}) : super(key: key);

  @override
  _FootballLoaderState createState() => _FootballLoaderState();
}

class _FootballLoaderState extends State<FootballLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);

    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, -10 * _animation.value),
          child: Transform.rotate(
            angle: _controller.value * 4 * 3.1416,
            child: Icon(
              Icons.sports_soccer,
              size: widget.size,
              color: Colors.yellow[700],
            ),
          ),
        );
      },
    );
  }
}

// Add this to your ApiService class
extension PlayerFetching on ApiService {
  Future<List<Player>> fetchAllPlayers(
    String tournamentId,
    String seasonId,
    String teamId,
  ) async {
    final List<Player> allPlayers = [];
    
    // 1. Get from top players API
    try {
      final topPlayers = await fetchTopPlayers(tournamentId, seasonId);
      allPlayers.addAll(topPlayers.where((p) => p.teamId == teamId));
    } catch (e) {
      debugPrint('Top players API error: $e');
    }

    // 2. Get from squad API
    try {
      final squadPlayers = await fetchTeamSquad(tournamentId, seasonId, teamId);
      allPlayers.addAll(squadPlayers);
    } catch (e) {
      debugPrint('Squad API error: $e');
      // Fallback to other sources if squad fails
      try {
        final perGamePlayers = await fetchPerGamePlayers(tournamentId, seasonId);
        allPlayers.addAll(perGamePlayers.where((p) => p.teamId == teamId));
      } catch (e) {
        debugPrint('Per-game fallback error: $e');
      }
    }

    // 3. Get from per-game stats API
    try {
      final perGamePlayers = await fetchPerGamePlayers(tournamentId, seasonId);
      allPlayers.addAll(perGamePlayers.where((p) => p.teamId == teamId));
    } catch (e) {
      debugPrint('Per-game API error: $e');
    }

    // Merge players and remove duplicates
    final playerMap = <String, Player>{};
    for (final player in allPlayers) {
      if (playerMap.containsKey(player.id)) {
        final existing = playerMap[player.id]!;
        playerMap[player.id] = existing.copyWith(
          rating: player.rating > existing.rating ? player.rating : existing.rating,
          matchCount: player.matchCount > existing.matchCount ? player.matchCount : existing.matchCount,
          goals: player.goals > existing.goals ? player.goals : existing.goals,
          teamName: player.teamName.isNotEmpty ? player.teamName : existing.teamName,
        );
      } else {
        playerMap[player.id] = player;
      }
    }

    return playerMap.values.toList();
  }

  Future<List<Player>> fetchTeamSquad(
    String tournamentId,
    String seasonId,
    String teamId,
  ) async {
    try {
      final response = await client.get(
        Uri.parse(
          'https://api.unik8s.com/api/v1/football/team/$teamId/squad?tournamentId=$tournamentId&seasonId=$seasonId',
        ),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final squad = data['data']['squad'] as List? ?? [];
        
        return squad.map((playerData) {
          return Player(
            id: playerData['player']['id']?.toString() ?? 'unknown',
            name: playerData['player']['name'] ?? 'Unknown Player',
            rating: 0.0,
            teamId: teamId,
            teamName: '',
            matchCount: 0,
            goals: 0,
          );
        }).toList();
      } else {
        throw Exception('Squad API failed with status ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Squad API error: $e');
    }
  }

  Future<List<Player>> fetchPerGamePlayers(
    String tournamentId,
    String seasonId,
  ) async {
    try {
      final response = await client.get(
        Uri.parse(
          'https://api.unik8s.com/api/v1/football/unique-tournament/$tournamentId/season/$seasonId/top-players-per-game/all/overall',
        ),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final players = data['data']['topPlayers']['goals'] as List? ?? [];
        
        return players.map((playerData) {
          return Player(
            id: playerData['player']['id']?.toString() ?? 'unknown',
            name: playerData['player']['name'] ?? 'Unknown Player',
            rating: (playerData['rating'] is num ? playerData['rating'].toDouble() : 0.0),
            teamId: playerData['team']['id']?.toString() ?? 'unknown',
            teamName: playerData['team']['name'] ?? '',
            matchCount: playerData['matches'] is int ? playerData['matches'] : 0,
            goals: playerData['goals'] is int ? playerData['goals'] : 0,
          );
        }).toList();
      } else {
        throw Exception('Per-game API failed with status ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Per-game API error: $e');
    }
  }

  Future<List<Player>> fetchTopPlayers(
    String tournamentId,
    String seasonId,
  ) async {
    try {
      final response = await client.get(
        Uri.parse(
          'https://api.unik8s.com/api/v1/football/unique-tournament/$tournamentId/season/$seasonId/top-players/overall',
        ),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final players = data['data']['topPlayers']['rating'] as List? ?? [];
        
        return players.map((playerData) {
          return Player(
            id: playerData['player']['id']?.toString() ?? 'unknown',
            name: playerData['player']['name'] ?? 'Unknown Player',
            rating: playerData['stat'] is int 
                ? playerData['stat'].toDouble()
                : playerData['stat'] is double
                  ? playerData['stat']
                  : 0.0,
            teamId: playerData['team']['id']?.toString() ?? 'unknown',
            teamName: playerData['team']['name'] ?? '',
            matchCount: 0,
            goals: 0,
          );
        }).toList();
      } else {
        throw Exception('Top players API failed with status ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Top players API error: $e');
    }
  }

  Future<Map<String, String>> fetchTeamNames(
    String tournamentId,
    String seasonId,
  ) async {
    try {
      final response = await client.get(
        Uri.parse(
          'https://api.unik8s.com/api/v1/football/unique-tournament/$tournamentId/season/$seasonId/top-teams/overall',
        ),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final teams = data['data']['topTeams']['goals'] as List? ?? [];
        
        final teamMap = <String, String>{};
        for (var teamData in teams) {
          final team = teamData['team'];
          if (team != null && team['id'] != null && team['name'] != null) {
            teamMap[team['id'].toString()] = team['name'];
          }
        }
        return teamMap;
      } else {
        throw Exception('Team names API failed with status ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Team names API error: $e');
    }
  }

  Future<Map<String, PlayerStats>> fetchPlayerStats(
    String tournamentId,
    String seasonId,
  ) async {
    try {
      final response = await client.get(
        Uri.parse(
          'https://api.unik8s.com/api/v1/football/unique-tournament/$tournamentId/season/$seasonId/top-players-per-game/all/overall',
        ),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final players = data['data']['topPlayers']['goals'] as List? ?? [];
        
        final statsMap = <String, PlayerStats>{};
        for (var playerData in players) {
          final playerId = playerData['player']['id']?.toString();
          if (playerId == null) continue;
          
          final currentStats = statsMap[playerId] ?? PlayerStats();
          
          statsMap[playerId] = currentStats.copyWith(
            matchCount: currentStats.matchCount + 1,
            // goals: currentStats.goals + (playerData['statistic'] is int ? playerData['statistic'] : 0),
          );
        }
        return statsMap;
      } else {
        throw Exception('Player stats API failed with status ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Player stats API error: $e');
    }
  }
}

class PlayerStats {
  final int matchCount;
  final int goals;

  PlayerStats({
    this.matchCount = 0,
    this.goals = 0,
  });

  PlayerStats copyWith({
    int? matchCount,
    int? goals,
  }) {
    return PlayerStats(
      matchCount: matchCount ?? this.matchCount,
      goals: goals ?? this.goals,
    );
  }
}

class Player {
  final String id;
  final String name;
  final double rating;
  final String teamId;
  final String teamName;
  final int matchCount;
  final int goals;

  Player({
    required this.id,
    required this.name,
    required this.rating,
    required this.teamId,
    required this.teamName,
    this.matchCount = 0,
    this.goals = 0,
  });
  
  Player copyWith({
    String? id,
    String? name,
    double? rating,
    String? teamId,
    String? teamName,
    int? matchCount,
    int? goals,
  }) {
    return Player(
      id: id ?? this.id,
      name: name ?? this.name,
      rating: rating ?? this.rating,
      teamId: teamId ?? this.teamId,
      teamName: teamName ?? this.teamName,
      matchCount: matchCount ?? this.matchCount,
      goals: goals ?? this.goals,
    );
  }
}