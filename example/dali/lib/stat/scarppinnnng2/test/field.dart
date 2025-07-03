import 'package:flutter/material.dart';
import 'player_model.dart';

class SoccerField extends StatelessWidget {
  final List<PlayerStat> players;

  const SoccerField({Key? key, required this.players}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.green[700],
      child: CustomPaint(
        painter: _FieldPainter(),
        child: Stack(
          children: [
            // Goalkeeper
            if (players.length > 0) _buildPlayer(players[0], Alignment(0, 0.8)),
            
            // Defenders (4)
            if (players.length > 1) _buildPlayer(players[1], Alignment(-0.5, 0.6)),
            if (players.length > 2) _buildPlayer(players[2], Alignment(-0.2, 0.6)),
            if (players.length > 3) _buildPlayer(players[3], Alignment(0.2, 0.6)),
            if (players.length > 4) _buildPlayer(players[4], Alignment(0.5, 0.6)),

            // Midfielders (4)
            if (players.length > 5) _buildPlayer(players[5], Alignment(-0.5, 0.3)),
            if (players.length > 6) _buildPlayer(players[6], Alignment(-0.2, 0.3)),
            if (players.length > 7) _buildPlayer(players[7], Alignment(0.2, 0.3)),
            if (players.length > 8) _buildPlayer(players[8], Alignment(0.5, 0.3)),

            // Forwards (2)
            if (players.length > 9) _buildPlayer(players[9], Alignment(-0.3, 0.0)),
            if (players.length > 10) _buildPlayer(players[10], Alignment(0.3, 0.0)),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayer(PlayerStat player, Alignment alignment) {
    return Align(
      alignment: alignment,
      child: Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.blue[700],
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(player.player.shortName, style: TextStyle(color: Colors.white)),
            Text("${player.rating} ⭐", style: TextStyle(fontSize: 10)),
            Text("${player.goals}G ${player.assists}A", style: TextStyle(fontSize: 10)),
          ],
        ),
      ),
    );
  }
}

class _FieldPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // Draw field markings
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
    canvas.drawLine(
      Offset(size.width / 2, 0),
      Offset(size.width / 2, size.height),
      paint,
    );
    canvas.drawCircle(Offset(size.width / 2, size.height / 2), 50, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}