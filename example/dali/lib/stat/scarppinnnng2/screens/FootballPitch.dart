import 'package:flutter/material.dart';
import 'dart:math';
import 'package:dali/stat/scarppinnnng2/models/PlayerDetail.dart';
import 'package:dali/stat/scarppinnnng2/screens/categoryScreem copy.dart';


class FootballPitch extends StatefulWidget {
  final List<Player> homePlayers;
  final List<Player> awayPlayers;

  const FootballPitch({
    super.key,
    required this.homePlayers,
    required this.awayPlayers,
  });

  @override
  _FootballPitchState createState() => _FootballPitchState();
}

class _FootballPitchState extends State<FootballPitch> {
  late List<Player> homePlayers;
  late List<Player> awayPlayers;
  
  @override
  void initState() {
    super.initState();
    homePlayers = widget.homePlayers;
    awayPlayers = widget.awayPlayers;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (details) {
        _movePlayerToPosition(details.localPosition);
      },
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF0A7E00),
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: CustomPaint(
          painter: PitchPainter(),
          child: Stack(
            children: [
              ..._buildPlayerWidgets(homePlayers, isHomeTeam: true),
              ..._buildPlayerWidgets(awayPlayers, isHomeTeam: false),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildPlayerWidgets(List<Player> players, {required bool isHomeTeam}) {
    return players.map((player) {
      return Positioned(
        left: player.position.dx - 15,
        top: player.position.dy - 15,
        child: Draggable(
          feedback: PlayerWidget(player: player, isHomeTeam: isHomeTeam),
          childWhenDragging: const SizedBox(),
          onDragEnd: (details) {
            setState(() {
              player.position = details.offset;
            });
          },
          child: PlayerWidget(player: player, isHomeTeam: isHomeTeam),
        ),
      );
    }).toList();
  }

  void _movePlayerToPosition(Offset position) {
    // Simple logic to move nearest player
    setState(() {
      final allPlayers = [...homePlayers, ...awayPlayers];
      allPlayers.sort((a, b) {
        final distanceA = (a.position - position).distance;
        final distanceB = (b.position - position).distance;
        return distanceA.compareTo(distanceB);
      });
      
      if (allPlayers.isNotEmpty) {
        allPlayers.first.position = position;
      }
    });
  }
}

class PitchPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    // Draw pitch outline
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
    
    // Center line
    canvas.drawLine(
      Offset(size.width / 2, 0),
      Offset(size.width / 2, size.height),
      paint,
    );
    
    // Center circle
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      size.width / 10,
      paint,
    );
    
    // Draw penalty areas (simplified)
    final penaltyWidth = size.width / 4;
    final penaltyHeight = size.height / 3;
    
    // Home penalty area
    canvas.drawRect(
      Rect.fromLTWH(0, (size.height - penaltyHeight) / 2, 
      20, penaltyHeight,
      paint,
    ));
    
    // Away penalty area
    canvas.drawRect(
      Rect.fromLTWH(size.width - 20, (size.height - penaltyHeight) / 2, 
      20, penaltyHeight,
      paint,
    ));
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

class PlayerWidget extends StatelessWidget {
  final Player player;
  final bool isHomeTeam;

  const PlayerWidget({
    super.key,
    required this.player,
    required this.isHomeTeam,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        color: isHomeTeam ? Colors.blue : Colors.red,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: Center(
        child: Text(
          player.number.toString(),
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}