import 'dart:math';

import 'package:flutter/material.dart';
import 'package:dali/stat/scarppinnnng2/models/TeamOfTheWeek.dart';
import 'package:dali/stat/scarppinnnng2/models/TeamOfWeekTeam.dart';
import 'package:dali/stat/scarppinnnng2/services/    api_service.dart';
import 'package:dali/stat/scarppinnnng2/models/Player.dart';
import 'package:dali/stat/scarppinnnng2/models/Team.dart';

class PlayerPitchScreen extends StatefulWidget {
  final String tournamentId;
  final String seasonId;

  const PlayerPitchScreen({
    required this.tournamentId,
    required this.seasonId,
    Key? key, required List<TeamOfWeekPlayer> players, required List<TeamOfWeekTeam> teams,
  }) : super(key: key);

  @override
  _PlayerPitchScreenState createState() => _PlayerPitchScreenState();
}

class _PlayerPitchScreenState extends State<PlayerPitchScreen> {
  late Future<List<Player>> _topPlayersFuture;
  late Future<List<Team>> _topTeamsFuture;
  String _selectedCategory = 'goals';
  String _selectedFormation = '4-3-3';
  List<Player> _currentPlayers = [];
  List<Offset> _positions = [];
  final GlobalKey _fieldKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    setState(() {
      _topPlayersFuture = ApiService().fetchTopPlayers(
        widget.tournamentId,
        widget.seasonId,
        _selectedCategory,
      ) as Future<List<Player>>;
      _topTeamsFuture = ApiService().fetchTopTeams(
        widget.tournamentId,
        widget.seasonId,
      ) as Future<List<Team>>;
    });
  }

  void _updateFormation(String newFormation) {
    setState(() {
      _selectedFormation = newFormation;
      if (_currentPlayers.isNotEmpty) {
        _positions = _calculatePositions(_currentPlayers.length);
      }
    });
  }

  List<Offset> _calculatePositions(int playerCount) {
    final positions = <Offset>[];
    final formationParts = _selectedFormation.split('-').map(int.parse).toList();
    int outfieldPlayers = playerCount - 1; // Subtract goalkeeper

    // Goalkeeper position (bottom center)
    positions.add(const Offset(0.5, 0.9));

    // Defenders
    double yDefense = 0.7;
    int defenders = formationParts[0];
    for (int i = 0; i < defenders && i < outfieldPlayers; i++) {
      final ratio = (i + 1) / (defenders + 1);
      positions.add(Offset(ratio, yDefense));
    }

    // Midfielders
    double yMidfield = 0.5;
    int midfielders = formationParts[1];
    for (int i = 0; i < midfielders && i < outfieldPlayers - defenders; i++) {
      final ratio = (i + 1) / (midfielders + 1);
      positions.add(Offset(ratio, yMidfield));
    }

    // Forwards
    double yAttack = 0.3;
    int forwards = formationParts.length > 2 ? formationParts[2] : 0;
    for (int i = 0; i < forwards && i < outfieldPlayers - defenders - midfielders; i++) {
      final ratio = (i + 1) / (forwards + 1);
      positions.add(Offset(ratio, yAttack));
    }

    return positions;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Player Positions'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: FutureBuilder<List<Player>>(
        future: _topPlayersFuture,
        builder: (context, playersSnapshot) {
          if (playersSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (playersSnapshot.hasError) {
            return Center(child: Text('Error: ${playersSnapshot.error}'));
          } else if (!playersSnapshot.hasData || playersSnapshot.data!.isEmpty) {
            return const Center(child: Text('No players available'));
          }
          
          // Initialize players and positions
          if (_currentPlayers.isEmpty) {
            _currentPlayers = playersSnapshot.data!.take(11).toList();
            _positions = _calculatePositions(_currentPlayers.length);
          }
          
          return FutureBuilder<List<Team>>(
            future: _topTeamsFuture,
            builder: (context, teamsSnapshot) {
              final teams = teamsSnapshot.data ?? [];
              
              return Column(
                children: [
                  _buildCategorySelector(),
                  _buildFormationSelector(),
                  _buildTeamSelector(teams),
                  Expanded(
                    child: _buildFootballField(teams),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildCategorySelector() {
    final categories = ['goals', 'assists', 'tackles', 'interceptions', 'saves'];
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.green[800],
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            const Icon(Icons.category, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButton<String>(
                value: _selectedCategory,
                isExpanded: true,
                dropdownColor: Colors.green[700],
                icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                style: const TextStyle(color: Colors.white, fontSize: 16),
                items: categories.map((category) {
                  return DropdownMenuItem<String>(
                    value: category,
                    child: Text(
                      category.toUpperCase(),
                      style: const TextStyle(fontSize: 16),
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedCategory = value;
                      _loadData();
                    });
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormationSelector() {
    final formations = ['4-3-3', '4-4-2', '3-5-2', '4-2-3-1', '3-4-3'];
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.green[800],
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            const Icon(Icons.grid_view, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButton<String>(
                value: _selectedFormation,
                isExpanded: true,
                dropdownColor: Colors.green[700],
                icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                style: const TextStyle(color: Colors.white, fontSize: 16),
                items: formations.map((formation) {
                  return DropdownMenuItem<String>(
                    value: formation,
                    child: Text(
                      formation,
                      style: const TextStyle(fontSize: 16),
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    _updateFormation(value);
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTeamSelector(List<Team> teams) {
    if (teams.isEmpty) return const SizedBox();
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.green[800],
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            const Icon(Icons.people, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                "Top Teams: ${teams.map((t) => t.shortName).join(', ')}",
                style: const TextStyle(color: Colors.white, fontSize: 16),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFootballField(List<Team> teams) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          width: constraints.maxWidth,
          height: constraints.maxHeight,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.green[700]!, Colors.green[400]!],
            ),
          ),
          child: Stack(
            children: [
              // Field markings
              Positioned.fill(
                child: CustomPaint(
                  painter: _FieldPainter(),
                ),
              ),
              
              // Players
              for (int i = 0; i < _currentPlayers.length; i++)
                if (i < _positions.length)
                  _buildPlayerWidget(i, constraints, teams),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPlayerWidget(int index, BoxConstraints constraints, List<Team> teams) {
    final player = _currentPlayers[index];
    final pos = _positions[index];
    final team = teams.firstWhere((t) => t.id == player.teamId, orElse: () => Team(id: '', name: '', shortName: ''));
    
    return Positioned(
      left: pos.dx * constraints.maxWidth - 40,
      top: pos.dy * constraints.maxHeight - 40,
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          color: Colors.blue[800]!.withOpacity(0.8),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _getShortName(player.name),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
            ),
            const SizedBox(height: 4),
            Text(
              team.shortName ?? '',
              style: const TextStyle(
                color: Colors.yellow,
                fontSize: 10,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              '${player.name} ${_selectedCategory}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getShortName(String fullName) {
    final parts = fullName.split(' ');
    if (parts.isEmpty) return '';
    if (parts.length == 1) return parts[0];
    return '${parts[0][0]}. ${parts.last}';
  }
}

class _FieldPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    
    // Field boundary
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
    
    // Center circle
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      min(size.width, size.height) / 8,
      paint,
    );
    
    // Center line
    canvas.drawLine(
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      paint,
    );
    
    // Goal areas
    final goalWidth = size.width / 3;
    final goalHeight = size.height / 6;
    
    // Top goal area
    canvas.drawRect(
      Rect.fromLTWH(
        size.width / 2 - goalWidth / 2,
        0,
        goalWidth,
        goalHeight
      ),
      paint,
    );
    
    // Bottom goal area
    canvas.drawRect(
      Rect.fromLTWH(
        size.width / 2 - goalWidth / 2,
        size.height - goalHeight,
        goalWidth,
        goalHeight
      ),
      paint,
    );
    
    // Goal nets
    final netPaint = Paint()
      ..color = Colors.white.withOpacity(0.5)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    
    // Top goal nets
    for (double y = 0; y < goalHeight; y += goalHeight / 5) {
      canvas.drawLine(
        Offset(size.width / 2 - goalWidth / 2, y),
        Offset(size.width / 2 + goalWidth / 2, y),
        netPaint,
      );
    }
    
    // Bottom goal nets
    for (double y = 0; y < goalHeight; y += goalHeight / 5) {
      canvas.drawLine(
        Offset(size.width / 2 - goalWidth / 2, size.height - goalHeight + y),
        Offset(size.width / 2 + goalWidth / 2, size.height - goalHeight + y),
        netPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}