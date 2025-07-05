import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as client;
import 'package:flutter/gestures.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';


import 'package:flutter/rendering.dart';



import 'dart:ui' as ui;

class FieldPainter extends CustomPainter {
  final List<Offset> points;
  final List<Offset> tacticalElements;
  final Color color;
  final double strokeWidth;

  FieldPainter({
    required this.points,
    required this.tacticalElements,
    this.color = Colors.yellow,
    this.strokeWidth = 3.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    // Draw freehand lines
    for (int i = 0; i < points.length - 1; i++) {
      if (points[i] != Offset.zero && points[i + 1] != Offset.zero) {
        canvas.drawLine(points[i], points[i + 1], paint);
      }
    }

    // Draw tactical elements (arrows, circles, etc.)
    final elementPaint = Paint()
      ..color = Colors.blue
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    for (final element in tacticalElements) {
      canvas.drawCircle(element, 8.0, elementPaint);
    }
  }

  @override
  bool shouldRepaint(FieldPainter oldDelegate) => true;
}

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

class _TeamLineupScreenState extends State<TeamLineupScreen> with SingleTickerProviderStateMixin {
  List<Player> _homePlayers = [];
  List<Player> _awayPlayers = [];
  Map<String, Offset> _homePositions = {};
  Map<String, Offset> _awayPositions = {};
  List<Offset> _drawingPoints = [];
  bool _isDrawingMode = false;
  bool _isLoading = true;
  String? _errorMessage;
  String _homeTeamName = "Home Team";
  String _awayTeamName = "Away Team";
  List<Offset> _tacticalElements = [];
  bool _showTacticalElements = true;
  
  // Formation state
  String _homeFormation = '4-4-2';
  String _awayFormation = '4-4-2';
  
  // Animation
  late AnimationController _animationController;
  late Animation<double> _ballAnimation;
  
  // Key for the field
  final GlobalKey _fieldKey = GlobalKey();

  Future<void> _saveFieldToGallery() async {
    try {
      final boundary = _fieldKey.currentContext?.findRenderObject();
      
      if (boundary == null || boundary is! RenderRepaintBoundary) {
        throw Exception('RenderRepaintBoundary not found. '
            'Is your widget wrapped in RepaintBoundary?');
      }

      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      
      if (byteData == null) throw Exception('Failed to get image bytes');
      
      final pngBytes = byteData.buffer.asUint8List();
      final result = await ImageGallerySaverPlus.saveImage(pngBytes);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['isSuccess'] 
              ? 'Saved to gallery!' 
              : 'Failed to save'),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  // Formation to position mappings
  final Map<String, List<Alignment>> _formationAlignments = {
    '3-4-3': [
      Alignment(0.0, 0.9),   // GK
      Alignment(-0.7, 0.7),  // CB
      Alignment(0.0, 0.7),   // CB
      Alignment(0.7, 0.7),   // CB
      Alignment(-0.8, 0.5),  // LM
      Alignment(-0.4, 0.5),  // CM
      Alignment(0.4, 0.5),   // CM
      Alignment(0.8, 0.5),   // RM
      Alignment(-0.5, 0.3),  // LW
      Alignment(0.0, 0.3),   // ST
      Alignment(0.5, 0.3),   // RW
    ],
    '3-5-2': [
      Alignment(0.0, 0.9),   // GK
      Alignment(-0.7, 0.7),  // CB
      Alignment(0.0, 0.7),   // CB
      Alignment(0.7, 0.7),   // CB
      Alignment(-0.8, 0.5),  // LM
      Alignment(-0.4, 0.5),  // CM
      Alignment(0.0, 0.5),   // CM
      Alignment(0.4, 0.5),   // CM
      Alignment(0.8, 0.5),   // RM
      Alignment(-0.4, 0.3),  // ST
      Alignment(0.4, 0.3),   // ST
    ],
    '4-3-3': [
      Alignment(0.0, 0.9),   // GK
      Alignment(-0.8, 0.7),  // LB
      Alignment(-0.4, 0.7),  // CB
      Alignment(0.4, 0.7),   // CB
      Alignment(0.8, 0.7),   // RB
      Alignment(-0.5, 0.5),  // CM
      Alignment(0.0, 0.5),   // CM
      Alignment(0.5, 0.5),   // CM
      Alignment(-0.5, 0.3),  // LW
      Alignment(0.0, 0.3),   // ST
      Alignment(0.5, 0.3),   // RW
    ],
    '4-4-2': [
      Alignment(0.0, 0.9),   // GK
      Alignment(-0.8, 0.7),  // LB
      Alignment(-0.4, 0.7),  // CB
      Alignment(0.4, 0.7),   // CB
      Alignment(0.8, 0.7),   // RB
      Alignment(-0.8, 0.5),  // LM
      Alignment(-0.4, 0.5),  // CM
      Alignment(0.4, 0.5),   // CM
      Alignment(0.8, 0.5),   // RM
      Alignment(-0.4, 0.3),  // ST
      Alignment(0.4, 0.3),   // ST
    ],
    '4-5-1': [
      Alignment(0.0, 0.9),   // GK
      Alignment(-0.8, 0.7),  // LB
      Alignment(-0.4, 0.7),  // CB
      Alignment(0.4, 0.7),   // CB
      Alignment(0.8, 0.7),   // RB
      Alignment(-0.8, 0.5),  // LM
      Alignment(-0.4, 0.5),  // CM
      Alignment(0.0, 0.5),   // CM
      Alignment(0.4, 0.5),   // CM
      Alignment(0.8, 0.5),   // RM
      Alignment(0.0, 0.3),   // ST
    ],
    '5-3-2': [
      Alignment(0.0, 0.9),   // GK
      Alignment(-0.8, 0.7),  // LWB
      Alignment(-0.4, 0.7),  // CB
      Alignment(0.0, 0.7),   // CB
      Alignment(0.4, 0.7),   // CB
      Alignment(0.8, 0.7),   // RWB
      Alignment(-0.4, 0.5),  // CM
      Alignment(0.0, 0.5),   // CM
      Alignment(0.4, 0.5),   // CM
      Alignment(-0.4, 0.3),  // ST
      Alignment(0.4, 0.3),   // ST
    ],
  };

  void _padToEleven(List<Player> players, String teamId, String teamName) {
    if (players.length > 11) {
      players.removeRange(11, players.length);
    }
    while (players.length < 11) {
      players.add(Player(
        id: 'placeholder_${players.length}',
        name: 'TBD',
        rating: 0.0,
        teamId: teamId,
        teamName: teamName,
        matchCount: 0,
        goals: 0,
      ));
    }
  }

  Widget _buildFormationSelector(String selectedFormation, ValueChanged<String> onChanged) {
    final formations = ['3-4-3', '3-5-2', '4-3-3', '4-4-2', '4-5-1', '5-3-2'];
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.green[800]!.withOpacity(0.8),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 6,
              offset: const Offset(0, 3),
            )
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Row(
          children: [
            const Icon(Icons.format_list_numbered, color: Colors.white, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: selectedFormation,
                  isExpanded: true,
                  dropdownColor: Colors.green[700],
                  icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                  elevation: 8,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                  items: formations.map((formation) {
                    final parts = formation.split('-');
                    return DropdownMenuItem<String>(
                      value: formation,
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.black26,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: parts.map((num) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 4),
                                  child: Text(
                                    num,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            formation,
                            style: const TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      onChanged(value);
                    }
                  },
                  selectedItemBuilder: (context) {
                    return formations.map((formation) {
                      return Center(
                        child: Text(
                          formation,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                            shadows: [
                              Shadow(
                                blurRadius: 4,
                                color: Colors.black,
                                offset: Offset(1, 1),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList();
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _loadPlayers() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await client.get(
        Uri.parse(
          'https://api.unik8s.com/api/v1/football/unique-tournament/${widget.tournamentId}/season/${widget.seasonId}/top-players/overall',
        ),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final topPlayers = data['data']['topPlayers'] as Map<String, dynamic>;
        final allPlayers = <Player>[];

        topPlayers.forEach((category, playerList) {
          for (final playerData in playerList as List) {
            try {
              final playerInfo = playerData['player'];
              final teamInfo = playerData['team'];
              final statistics = playerData['statistics'];

              if (playerInfo == null || teamInfo == null) continue;

              allPlayers.add(Player(
                id: playerInfo['id']?.toString() ?? 'unknown',
                name: playerInfo['name'] ?? 'Unknown Player',
                rating: (playerData['stat'] is num) ? playerData['stat'].toDouble() : 0.0,
                teamId: teamInfo['id']?.toString() ?? 'unknown',
                teamName: teamInfo['name'] ?? '',
                matchCount: statistics?['appearances'] is int ? statistics['appearances'] : 0,
                goals: 0,
              ));
            } catch (e) {
              debugPrint('Error parsing player: $e');
            }
          }
        });

        final playerMap = <String, Player>{};
        for (final player in allPlayers) {
          if (playerMap.containsKey(player.id)) {
            if (player.rating > playerMap[player.id]!.rating) {
              playerMap[player.id] = player;
            }
          } else {
            playerMap[player.id] = player;
          }
        }

        final uniquePlayers = playerMap.values.toList();

        final homePlayers = uniquePlayers
            .where((p) => p.teamId == widget.homeTeamId)
            .toList();
        final awayPlayers = uniquePlayers
            .where((p) => p.teamId == widget.awayTeamId)
            .toList();

        if (homePlayers.isNotEmpty) _homeTeamName = homePlayers.first.teamName;
        if (awayPlayers.isNotEmpty) _awayTeamName = awayPlayers.first.teamName;

        setState(() {
          _padToEleven(homePlayers, widget.homeTeamId, _homeTeamName);
          _padToEleven(awayPlayers, widget.awayTeamId, _awayTeamName);
          _homePlayers = homePlayers;
          _awayPlayers = awayPlayers;
          _isLoading = false;
          _calculateFormationPositions();
        });
      } else {
        throw Exception('API failed with status ${response.statusCode}');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Failed to load players: ${e.toString().replaceAll('Exception: ', '')}';
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _loadPlayers();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    
    _ballAnimation = Tween<double>(begin: -5, end: 5).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );
    
    _calculateFormationPositions();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // Convert alignment to position
  Offset _alignmentToPosition(Alignment alignment, Size size) {
    return Offset(
      (alignment.x + 1) / 2 * size.width,
      (alignment.y + 1) / 2 * size.height,
    );
  }

  // Update formations
  void _updateHomeFormation(String value) {
    setState(() {
      _homeFormation = value;
      _calculateFormationPositions();
    });
  }

  void _updateAwayFormation(String value) {
    setState(() {
      _awayFormation = value;
      _calculateFormationPositions();
    });
  }

  // Calculate positions based on formations
  void _calculateFormationPositions() {
    final homeAlignments = _formationAlignments[_homeFormation] ?? _formationAlignments['4-4-2']!;
    final awayAlignments = _formationAlignments[_awayFormation] ?? _formationAlignments['4-4-2']!;
    
    _homePositions = {};
    _awayPositions = {};
    
    // We'll calculate actual positions in the build method when we have size context
  }

  Widget _buildFootballField() {
    return RepaintBoundary(
      key: _fieldKey,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final pitchWidth = constraints.maxWidth;
          final pitchHeight = constraints.maxHeight;
          final lineColor = Colors.white.withOpacity(0.8);
          const lineWidth = 2.0;  
          
          return GestureDetector(
            onPanStart: (details) {
              if (_isDrawingMode) {
                setState(() => _drawingPoints.add(details.localPosition));
              }
            },
            onPanUpdate: (details) {
              if (_isDrawingMode) {
                setState(() => _drawingPoints.add(details.localPosition));
              }
            },
            onPanEnd: (details) {
              if (_isDrawingMode) _drawingPoints.add(Offset.zero);
            },
            child: Container(
              width: constraints.maxWidth,
              height: constraints.maxHeight,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.green[700]!, Colors.green[400]!],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Stack(
                children: [
                  CustomPaint(
      painter: FieldPainter(
        points: _drawingPoints,
        tacticalElements: _tacticalElements,
      ),
      size: Size(pitchWidth, pitchHeight),
    ),
                  // Field markings
                  Positioned(
                    top: 0,
                    bottom: 0,
                    left: pitchWidth / 2 - lineWidth / 2,
                    child: VerticalDivider(
                      color: lineColor,
                      thickness: lineWidth,
                      width: lineWidth,
                    ),
                  ),

                  // Center circle
                  Center(
                    child: Container(
                      width: pitchWidth * 0.2,
                      height: pitchWidth * 0.2,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: lineColor, width: lineWidth),
                      ),
                    ),
                  ),

                  // Top penalty area
                  Positioned(
                    top: 0,
                    left: pitchWidth * 0.2,
                    child: Container(
                      width: pitchWidth * 0.6,
                      height: pitchHeight * 0.2,
                      decoration: BoxDecoration(
                        border: Border(
                          left: BorderSide(color: lineColor, width: lineWidth),
                          right: BorderSide(color: lineColor, width: lineWidth),
                          bottom: BorderSide(color: lineColor, width: lineWidth),
                        ),
                      ),
                      child: Stack(
                        children: [
                          // Top goal area
                          Positioned(
                            bottom: 70,
                            left: pitchWidth * 0.15,
                            child: Container(
                              width: pitchWidth * 0.3,
                              height: pitchHeight * 0.08,
                              decoration: BoxDecoration(
                                border: Border(
                                  left: BorderSide(color: lineColor, width: lineWidth),
                                  right: BorderSide(color: lineColor, width: lineWidth),
                                  bottom: BorderSide(color: lineColor, width: lineWidth),
                                ),
                              ),
                            ),
                          ),
                          
                          // Top goal
                          Positioned(
                            top: 0,
                            left: pitchWidth * 0.3,
                            child: Container(
                              width: pitchWidth * 0.1,
                              height: 1,
                              decoration: BoxDecoration(
                                color: lineColor,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Bottom penalty area (mirror of top)
                  Positioned(
                    bottom: -2,
                    left: pitchWidth * 0.2,
                    child: Container(
                      width: pitchWidth * 0.6,
                      height: pitchHeight * 0.2,
                      decoration: BoxDecoration(
                        border: Border(
                          left: BorderSide(color: lineColor, width: lineWidth),
                          right: BorderSide(color: lineColor, width: lineWidth),
                          top: BorderSide(color: lineColor, width: lineWidth),
                        ),
                      ),
                      child: Stack(
                        children: [
                          // Bottom goal area
                          Positioned(
                            top: 60,
                            left: pitchWidth * 0.15,
                            child: Container(
                              width: pitchWidth * 0.3,
                              height: pitchHeight * 0.08,
                              decoration: BoxDecoration(
                                border: Border(
                                  left: BorderSide(color: lineColor, width: lineWidth),
                                  right: BorderSide(color: lineColor, width: lineWidth),
                                  top: BorderSide(color: lineColor, width: lineWidth),
                                ),
                              ),
                            ),
                          ),
                          
                          // Bottom goal
                          Positioned(
                            bottom: 0,
                            left: pitchWidth * 0.3,
                            child: Container(
                              width: pitchWidth * 0.1,
                              height: 4,
                              decoration: BoxDecoration(
                                color: lineColor,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Corner arcs (top-left)
                  Positioned(
                    top: 0,
                    left: 0,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        border: Border(
                          left: BorderSide(color: lineColor, width: lineWidth),
                          top: BorderSide(color: lineColor, width: lineWidth),
                        ),
                        borderRadius: BorderRadius.only(
                          topRight: Radius.circular(20),
                        ),
                      ),
                    ),
                  ),

                  // Top-right corner
                  Positioned(
                    top: 0,
                    right: 0,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        border: Border(
                          right: BorderSide(color: lineColor, width: lineWidth),
                          top: BorderSide(color: lineColor, width: lineWidth),
                        ),
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(20),
                        ),
                      ),
                    ),
                  ),

                  // Bottom-left corner
                  Positioned(
                    bottom: 0,
                    left: 0,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        border: Border(
                          left: BorderSide(color: lineColor, width: lineWidth),
                          bottom: BorderSide(color: lineColor, width: lineWidth),
                        ),
                        borderRadius: BorderRadius.only(
                          bottomRight: Radius.circular(20),
                        ),
                      ),
                    ),
                  ),

                  // Bottom-right corner
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        border: Border(
                          right: BorderSide(color: lineColor, width: lineWidth),
                          bottom: BorderSide(color: lineColor, width: lineWidth),
                        ),
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(20),
                        ),
                      ),
                    ),
                  ),

                  // Draw saved tactical elements
                  if (_showTacticalElements)
                    for (final element in _tacticalElements)
                      Positioned(
                        left: element.dx - 10,
                        top: element.dy - 10,
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.blue, width: 2),
                          ),
                        ),
                      ),

                  // Players on top
                  ..._buildPlayers(_homePlayers, true, Size(pitchWidth, pitchHeight)),
                  ..._buildPlayers(_awayPlayers, false, Size(pitchWidth, pitchHeight)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
List<Widget> _buildPlayers(List<Player> players, bool isHomeTeam, Size pitchSize) {
  final positions = isHomeTeam ? _homePositions : _awayPositions;
  final formation = isHomeTeam ? _homeFormation : _awayFormation;
  
  // Get original alignments
  final originalAlignments = _formationAlignments[formation] ?? _formationAlignments['4-4-2']!;
  
  // For away team: flip Y-coordinates to position on opposite side
  final alignments = isHomeTeam 
      ? originalAlignments 
      : originalAlignments.map((align) => Alignment(align.x, -align.y)).toList();
  
  // Convert to List first before using asMap()
  final playerList = players.take(11).toList();
  
  return playerList.asMap().entries.map((entry) {
    final index = entry.key;
    final player = entry.value;
    
    // Calculate position with flipped Y for away team
    final position = positions[player.id] ?? 
        _alignmentToPosition(
          alignments[index < alignments.length ? index : 0], 
          pitchSize
        );
    
    if (positions[player.id] == null) {
      positions[player.id] = position;
    }
    
    return Positioned(
      left: position.dx - 25,
      top: position.dy - 25,
      child: GestureDetector(
        onPanUpdate: (details) {
          if (!_isDrawingMode) {
            setState(() {
              positions[player.id] = Offset(
                position.dx + details.delta.dx,
                position.dy + details.delta.dy
              );
            });
          }
        },
        child: _buildPlayerCard(player, isHomeTeam, index),
      ),
    );
  }).toList();
}
  // Build players with formation positions
//  List<Widget> _buildPlayers(List<Player> players, bool isHomeTeam, Size pitchSize) {
//     final positions = isHomeTeam ? _homePositions : _awayPositions;
//     final formation = isHomeTeam ? _homeFormation : _awayFormation;
//     final alignments = _formationAlignments[formation] ?? _formationAlignments['4-4-2']!;
    
//     // Only process first 11 players
//     final playersToShow = players.take(11).toList();
    
//     return playersToShow.asMap().entries.map((entry) {
//       final index = entry.key;
//       final player = entry.value;
      
//       // Get or calculate position - ensure index is within bounds
//       final position = positions[player.id] ?? 
//           (index < alignments.length 
//             ? _alignmentToPosition(alignments[index], pitchSize)
//             : Offset(pitchSize.width / 2, pitchSize.height / 2));
      
//       if (positions[player.id] == null) {
//         positions[player.id] = position;
//       }
      
//       return Positioned(
//         left: position.dx - 25,
//         top: position.dy - 25,
//         child: GestureDetector(
//           onPanUpdate: (details) {
//             if (!_isDrawingMode) {
//               setState(() {
//                 positions[player.id] = Offset(
//                   position.dx + details.delta.dx,
//                   position.dy + details.delta.dy
//                 );
//               });
//             }
//           },
//           child: _buildPlayerCard(player, isHomeTeam, index),
//         ),
//       );
//     }).toList();
//   }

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: _ballAnimation,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, _ballAnimation.value),
                  child: Icon(
                    Icons.sports_soccer,
                    color: Colors.yellow[700],
                    size: 28,
                  ),
                );
              },
            ),
            const SizedBox(width: 12),
            const Text(
              'Fixtures',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        backgroundColor: Colors.green[800],
        actions: [],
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
        // Formation selectors
        Row(
          children: [
            Expanded(
              child: _buildFormationSelector(
                _homeFormation,
                _updateHomeFormation,
              ),
            ),
            Expanded(
              child: _buildFormationSelector(
                _awayFormation,
                _updateAwayFormation,
              ),
            ),
          ],
        ),
        
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildTeamHeader(_homeTeamName, true),
              _buildTeamHeader(_awayTeamName, false),
            ],
          ),
        ),
       Row(
  mainAxisAlignment: MainAxisAlignment.center,
  children: [
    FilledButton.icon(
      onPressed: () => setState(() => _isDrawingMode = !_isDrawingMode),
      icon: Icon(_isDrawingMode ? Icons.pan_tool_alt : Icons.brush),
      label: Text(_isDrawingMode ? 'Move Mode' : 'Draw Mode'),
      style: FilledButton.styleFrom(
        backgroundColor: Colors.grey.shade700,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    const SizedBox(width: 10),
    FilledButton.icon(
      onPressed: () => setState(() => _drawingPoints.clear()),
      icon: const Icon(Icons.clear),
      label: const Text('Clear'),
      style: FilledButton.styleFrom(
        backgroundColor: Colors.grey.shade600,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    const SizedBox(width: 10),
    FilledButton.icon(
      onPressed: () => setState(() => _showTacticalElements = !_showTacticalElements),
      icon: Icon(_showTacticalElements ? Icons.visibility : Icons.visibility_off),
      label: Text(_showTacticalElements ? '' : ''),
      style: FilledButton.styleFrom(
        backgroundColor: Colors.grey.shade700,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), 
      ),
    ),
    const SizedBox(width: 10),
    FilledButton.icon(
      onPressed: _saveFieldToGallery,
      icon: const Icon(Icons.save_alt),
      label: const Text('Save'),
      style: FilledButton.styleFrom(
        backgroundColor: Colors.grey.shade800,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
  ],
),

        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: _buildFootballField(),
          ),
        ),
      ],
    );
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