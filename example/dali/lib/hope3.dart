import 'package:flutter/material.dart';
import 'dart:math';

import 'package:dali/l.dart';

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
            return Stack(
              children: [
                // Stadium background with parallax
                Transform.translate(
                  offset: Offset(_offsetX * 0.2, _offsetY * 0.2),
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
                
                // Players
                _buildPlayer(
                  position: Offset(300 * sin(time * 0.7), 500 * cos(time * 0.9)),
                  color: Colors.blue,
                  number: 7,
                  isMoving: true,
                ),
                _buildPlayer(
                  position: Offset(600 * sin(time * 1.2), 300 * cos(time * 0.8)),
                  color: Colors.red,
                  number: 9,
                  isMoving: true,
                ),
                _buildPlayer(
                  position: Offset(300 * sin(time * 2), 200 * cos(time * 2.1)),
                  color: Colors.blue,
                  number: 10,
                  isMoving: true,
                ),
                _buildPlayer(
                  position: Offset(300 * sin(time * 1.3), 100 * cos(time * 0.7)),
                  color: Colors.red,
                  number: 5,
                  isMoving: true,
                ),
                
                // Ball
                Transform.translate(
                  offset: Offset(
                    _offsetX + 400 * sin(time * 1.5),
                    _offsetY + 600 * sin(2 * time * 1.5),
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
                        "AI tactical Analysis",
                        style: TextStyle(
                          fontSize: 24,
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
                          Positioned(
              bottom: 80,
              left: 0,
              right: 0,
              child: Center(
                child: ElevatedButton(
                  onPressed: () {
Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const LoginScreen()
            ) )  ;
            }                ,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00C853),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 10,
                    shadowColor: Colors.greenAccent.withOpacity(0.5),
                  ),
                  child: const Text(
                    "START THE EXPERIENCE",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),),),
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

  Widget _buildPlayer({
    required Offset position,
    required Color color,
    required int number,
    required bool isMoving,
  }) {
    return Transform.translate(
      offset: Offset(_offsetX + position.dx, _offsetY + position.dy),
      child: Transform.scale(
        scale: _scale,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color,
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
              number.toString(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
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
    
    // Draw penalty areas
    canvas.drawRect(Rect.fromCenter(center: Offset(40, center.dy), width: 40, height: 100), paint);
    canvas.drawRect(Rect.fromCenter(center: Offset(size.width - 40, center.dy), width: 40, height: 100), paint);
    
    // Draw penalty arcs
    canvas.drawRect(Rect.fromCenter(center: Offset(40, center.dy), width: 40, height: 100), paint);
    canvas.drawRect(Rect.fromCenter(center: Offset(size.width - 40, center.dy), width: 40, height: 100), paint);
    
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