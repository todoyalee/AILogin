import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(const Football3DApp());
}

class Football3DApp extends StatelessWidget {
  const Football3DApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '3D Football Experience',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: Colors.black,
      ),
      home: const Football3DExperience(),
    );
  }
}

class Football3DExperience extends StatefulWidget {
  const Football3DExperience({super.key});

  @override
  State<Football3DExperience> createState() => _Football3DExperienceState();
}

class _Football3DExperienceState extends State<Football3DExperience>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  double _offsetX = 0.0;
  double _offsetY = 0.0;
  double _scale = 1.0;
  double _prevScale = 1.0;
  Offset _prevOffset = Offset.zero;
  double _perspectiveValue = 0.001;

  // Player positions relative to center
  final List<Offset> _playerPositions = [
    const Offset(-100, -30),
    const Offset(80, -30),
    const Offset(-90, 30),
    const Offset(50, 30),
    const Offset(0, 0), // Center player
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 30),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onScaleStart(ScaleStartDetails details) {
    _prevScale = _scale;
    _prevOffset = details.focalPoint;
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    setState(() {
      // Scale
      _scale = (_prevScale * details.scale).clamp(0.5, 3.0);
      
      // Translation (pan)
      final newOffset = details.focalPoint - _prevOffset;
      _offsetX += newOffset.dx / _scale;
      _offsetY += newOffset.dy / _scale;
      _prevOffset = details.focalPoint;
      
      // Perspective adjustment
      _perspectiveValue = 0.001 + (_scale - 0.5) * 0.002;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onScaleStart: _onScaleStart,
        onScaleUpdate: _onScaleUpdate,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final time = _controller.value * 2 * pi;
            final screenCenter = MediaQuery.of(context).size.center(Offset.zero);
            
            return Stack(
              children: [
                // Stadium background with parallax
                Transform.translate(
                  offset: Offset(_offsetX * 4, _offsetY * 2),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment.center,
                        radius: 1.5,
                        colors: [
                          Colors.grey.shade900,
                          Colors.black,
                        ],
                      ),
                    ),
                  ),
                ),
                
                // Field with 3D perspective
                Center(
                  child: Transform(
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, _perspectiveValue)
                      ..rotateX(-0.1)
                      ..rotateY(0.1)
                      ..translate(_offsetX, _offsetY)
                      ..scale(_scale),
                    child: Container(
                      width: 300,
                      height: 200,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            const Color(0xFF2E7D32),
                            const Color(0xFF1B5E20),
                          ],
                          stops: const [0.0, 1.0],
                        ),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: CustomPaint(
                        painter: FootballFieldPainter(),
                      ),
                    ),
                  ),
                ),
                
                // Players - positioned in center field
                ..._buildPlayers(time),
                
                // Ball - centered and moving
                Transform.translate(
                  offset: Offset(
                    screenCenter.dx + _offsetX + 100 * sin(time * 3.5),
                    screenCenter.dy + _offsetY + 90 * sin(2 * time * 1.5),
                  ),
                  child: Transform.scale(
                    scale: _scale,
                    child: Transform(
                      transform: Matrix4.rotationX(0.5)
                        ..rotateY(time * 3)
                        ..rotateZ(time * 0.5),
                      alignment: Alignment.center,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const RadialGradient(
                            colors: [Colors.white, Colors.grey],
                            stops: [0.7, 1.0],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.8),
                              blurRadius: 10,
                              spreadRadius: 2,
                            )
                          ],
                        ),
                        child: const Center(
                          child: Text(
                            "⚽",
                            style: TextStyle(fontSize: 14),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                
                // UI Overlay
                Positioned(
                  bottom: 30,
                  left: 0,
                  right: 0,
                  child: Column(
                    children: [
                      const Text(
                        "CENTERED 3D FOOTBALL EXPERIENCE",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.touch_app, color: Colors.green),
                          const SizedBox(width: 10),
                          Text(
                            "Pinch to zoom • Drag to move",
                            style: TextStyle(
                              color: Colors.grey.shade300,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  List<Widget> _buildPlayers(double time) {
    final screenCenter = MediaQuery.of(context).size.center(Offset.zero);
    final playerNumbers = [7, 9, 10, 5, 11]; // Center player is 11
    final teamColors = [
      Colors.blue,
      Colors.red,
      Colors.blue,
      Colors.red,
      Colors.blue // Center player is blue
    ];
    
    return List.generate(_playerPositions.length, (index) {
      // Add subtle movement to players
      final movement = Offset(
        10 * sin(time * (0.7 + index * 0.2)),
        10 * cos(time * (0.9 + index * 0.3)),
      );
      
      return Transform.translate(
        offset: Offset(
          screenCenter.dx + _offsetX + _playerPositions[index].dx + movement.dx,
          screenCenter.dy + _offsetY + _playerPositions[index].dy + movement.dy,
        ),
        child: Transform.scale(
          scale: _scale,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: teamColors[index],
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.5),
                  blurRadius: 10,
                  spreadRadius: 2,
                )
              ],
            ),
            child: Center(
              child: Text(
                playerNumbers[index].toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}

class FootballFieldPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    // Draw outer rectangle
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
    
    // Draw center line
    canvas.drawLine(Offset(center.dx, 0), Offset(center.dx, size.height), paint);
    
    // Draw center circle
    canvas.drawCircle(center, 30, paint);
    canvas.drawCircle(center, 5, Paint()..color = Colors.white..style = PaintingStyle.fill);
    
    // Draw penalty areas
    canvas.drawRect(Rect.fromCenter(center: Offset(40, center.dy), width: 40, height: 100), paint);
    canvas.drawRect(Rect.fromCenter(center: Offset(size.width - 40, center.dy), width: 40, height: 100), paint);
    
    // Draw penalty arcs
canvas.drawArc(
  Rect.fromCircle(center: Offset(40, center.dy), radius: 35),
  0,               // start angle in radians
  pi,              // sweep angle
  false,           // useCenter: whether to connect the center of the arc
  paint            // paint object
);   
canvas.drawArc(
  Rect.fromCircle(center: Offset(size.width - 40, center.dy), radius: 35),
  0,
  -pi,
  false,
  paint
);
    
    // Draw goals
    canvas.drawRect(Rect.fromCenter(center: Offset(-5, center.dy), width: 10, height: 60), paint);
    canvas.drawRect(Rect.fromCenter(center: Offset(size.width + 5, center.dy), width: 10, height: 60), paint);
    
    // Draw grass details
    final grassPaint = Paint()
      ..color = const Color(0xFF388E3C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    
    for (double i = 10; i < size.height; i += 15) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), grassPaint);
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

extension ScreenCenter on Size {
  Offset center(Offset origin) => Offset(width / 2 - origin.dx, height / 2 - origin.dy);
}