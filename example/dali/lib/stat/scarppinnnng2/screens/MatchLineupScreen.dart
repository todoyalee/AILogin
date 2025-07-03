import 'package:flutter/material.dart';
import 'package:dali/stat/scarppinnnng2/models/Match.dart';

class MatchLineupScreen extends StatefulWidget {
  final Match match;

  const MatchLineupScreen({Key? key, required this.match}) : super(key: key);

  @override
  State<MatchLineupScreen> createState() => _MatchLineupScreenState();
}

class _MatchLineupScreenState extends State<MatchLineupScreen> {
  late Animation<double> _ballAnimation;
    late AnimationController _animationController;


  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _ballAnimation = Tween<double>(begin: -5, end: 5).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ) );
  }
  // Player positions (dummy data - in real app, fetch from API)
  final List<Offset> homePositions = [
    const Offset(0.2, 0.85), // GK
    const Offset(0.15, 0.7), // LB
    const Offset(0.3, 0.7),  // CB1
    const Offset(0.45, 0.7), // CB2
    const Offset(0.6, 0.7),  // RB
    const Offset(0.2, 0.55), // LM
    const Offset(0.4, 0.55), // CM
    const Offset(0.6, 0.55), // RM
    const Offset(0.3, 0.4),  // ST1
    const Offset(0.5, 0.4),  // ST2
  ];

  final List<Offset> awayPositions = [
    const Offset(0.8, 0.15), // GK
    const Offset(0.15, 0.3), // LB
    const Offset(0.3, 0.3),  // CB1
    const Offset(0.45, 0.3), // CB2
    const Offset(0.6, 0.3),  // RB
    const Offset(0.2, 0.45), // LM
    const Offset(0.4, 0.45), // CM
    const Offset(0.6, 0.45), // RM
    const Offset(0.3, 0.6),  // ST1
    const Offset(0.5, 0.6),  // ST2
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:AppBar(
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
        actions: [
          // IconButton(
          //   icon: const Icon(Icons.refresh, color: Colors.yellow),
          //   onPressed: _loadRounds,
          // ),
        ],
      ),
      body: InteractiveField(
        homePositions: homePositions,
        awayPositions: awayPositions,
        homeTeam: widget.match.homeTeam.name,
        awayTeam: widget.match.awayTeam.name,
        homeScore: widget.match.homeScore.current,
        awayScore: widget.match.awayScore.current,
      ),
    );
  }
}

class InteractiveField extends StatefulWidget {
  final List<Offset> homePositions;
  final List<Offset> awayPositions;
  final String homeTeam;
  final String awayTeam;
  final int homeScore;
  final int awayScore;

  const InteractiveField({
    Key? key,
    required this.homePositions,
    required this.awayPositions,
    required this.homeTeam,
    required this.awayTeam,
    required this.homeScore,
    required this.awayScore,
  }) : super(key: key);

  @override
  State<InteractiveField> createState() => _InteractiveFieldState();
}

class _InteractiveFieldState extends State<InteractiveField> {
  late List<Offset> homePositions;
  late List<Offset> awayPositions;

  @override
  void initState() {
    super.initState();
    homePositions = List.from(widget.homePositions);
    awayPositions = List.from(widget.awayPositions);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final fieldWidth = size.width;
    final fieldHeight = size.height - 200;

    return Column(
      children: [
        // Score display
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.green.shade800,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Text(
                widget.homeTeam,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
              Text(
                '${widget.homeScore} - ${widget.awayScore}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                widget.awayTeam,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        
        // Interactive field
        Expanded(
          child: Stack(
            children: [
              // Football field background
              Container(
                width: fieldWidth,
                height: fieldHeight,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.green.shade600, Colors.green.shade800],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: CustomPaint(
                  painter: FieldPainter(),
                ),
              ),
              
              // Home team players
              ..._buildPlayers(homePositions, fieldWidth, fieldHeight, Colors.blue),
              
              // Away team players
              ..._buildPlayers(awayPositions, fieldWidth, fieldHeight, Colors.red),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _buildPlayers(
    List<Offset> positions,
    double width,
    double height,
    Color color,
  ) {
    return positions.map((position) {
      return Positioned(
        left: position.dx * width,
        top: position.dy * height,
        child: Draggable(
          feedback: PlayerWidget(color: color),
          childWhenDragging: PlayerWidget(color: color.withOpacity(0.5)),
          onDragEnd: (details) {
            final newPosition = Offset(
              details.offset.dx / width,
              details.offset.dy / height,
            );
            setState(() {
              final index = positions.indexOf(position);
              positions[index] = newPosition;
            });
          },
          child: PlayerWidget(color: color),
        ),
      );
    }).toList();
  }
}

class PlayerWidget extends StatelessWidget {
  final Color color;

  const PlayerWidget({Key? key, required this.color}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
      ),
    );
  }
}

class FieldPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // Outer rectangle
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
      size.width * 0.1,
      paint,
    );

    // Penalty areas (simplified)
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.25, size.width * 0.2, size.height * 0.5),
      paint,
    );
    canvas.drawRect(
      Rect.fromLTWH(
        size.width * 0.8, 
        size.height * 0.25, 
        size.width * 0.2, 
        size.height * 0.5,
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}