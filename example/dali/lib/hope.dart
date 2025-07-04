import 'package:flutter/material.dart';
import 'dart:math';
import 'package:flutter/services.dart';



class FF3 extends StatelessWidget {
  const FF3({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Football AR Experience',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: const Color(0xFF0A0E21),
      ),
      home: const ARFootballOnboarding(),
    );
  }
}

class ARFootballOnboarding extends StatefulWidget {
  const ARFootballOnboarding({super.key});

  @override
  _ARFootballOnboardingState createState() => _ARFootballOnboardingState();
}

class _ARFootballOnboardingState extends State<ARFootballOnboarding> 
    with SingleTickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  double _scale = 1.0;
  double _previousScale = 1.0;
  Offset _offset = Offset.zero;
  Offset _previousOffset = Offset.zero;
  late AnimationController _animationController;
  final List<Player> _players = [];
  final List<ARTrackingPoint> _trackingPoints = [];
  double _ballRotation = 0.0;
  Offset _ballPosition = const Offset(0, 0);
  bool _showField = false;
  bool _showPlayers = false;

  final List<Map<String, dynamic>> _onboardingData = [
    {
      "title": "EXPERIENCEeee FOOTBALL IN AR",
      "subtitle": "Bring the stadium to your living room ",
      "color": Color(0xFF1A237E),
    },
    {
      "title": "VIRTUAL MATCH ANALYSIS",
      "subtitle": "Analyze player positions and tactics ",
      "color": Color(0xFF01579B),
    },
    {
      "title": "INTERACTIVE TRAINING",
      "subtitle": "Practice skills with virtual players and targets",
      "color": Color(0xFF004D40),
    },
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
    
    // Initialize players
    for (int i = 0; i < 10; i++) {
      _players.add(Player(
        id: i,
        position: Offset(
          (Random().nextDouble() * 500 - 250),
          (Random().nextDouble() * 300 - 150),
        ),
        color: Color.lerp(
          const Color(0xFF2196F3),
          const Color(0xFF4CAF50),
          i / 10,
        )!,
        speed: 0.5 + Random().nextDouble() * 1.0,
        direction: Random().nextDouble() * 2 * pi,
      ));
    }
    
    // Initialize tracking points
    for (int i = 0; i < 20; i++) {
      _trackingPoints.add(ARTrackingPoint(
        position: Offset(
          (Random().nextDouble() * 600 - 300),
          (Random().nextDouble() * 400 - 200),
        ),
        size: 8 + Random().nextDouble() * 8,
        speed: 0.2 + Random().nextDouble() * 0.5,
      ));
    }
    
    // Start animations
    Future.delayed(const Duration(milliseconds: 300), () {
      setState(() => _showField = true);
    });
    Future.delayed(const Duration(milliseconds: 800), () {
      setState(() => _showPlayers = true);
      _startAnimations();
    });
  }

  void _startAnimations() {
    // Update players and tracking points continuously
    _animationController.addListener(() {
      setState(() {
        // Rotate ball
        _ballRotation += 0.05;
        
        // Move ball in a figure-8 pattern
        final time = DateTime.now().millisecondsSinceEpoch / 1000;
        _ballPosition = Offset(
          100 * sin(time),
          50 * sin(2 * time),
        );
        
        // Update players
        for (var player in _players) {
          player.position += Offset(
            cos(player.direction) * player.speed,
            sin(player.direction) * player.speed,
          );
          
          // Bounce off imaginary walls
          if (player.position.dx.abs() > 250 || player.position.dy.abs() > 150) {
            player.direction = (player.direction + pi + Random().nextDouble() - 0.5) % (2 * pi);
          }
        }
        
        // Update tracking points
        for (var point in _trackingPoints) {
          point.position += Offset(
            cos(point.direction) * point.speed,
            sin(point.direction) * point.speed,
          );
          
          // Change direction occasionally
          if (Random().nextDouble() < 0.02) {
            point.direction = Random().nextDouble() * 2 * pi;
          }
        }
      });
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _onScaleStart(ScaleStartDetails details) {
    _previousScale = _scale;
    _previousOffset = details.focalPoint;
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    setState(() {
      _scale = (_previousScale * details.scale).clamp(0.8, 3.0);
      
      // Calculate new offset based on panning
      final newOffset = _offset + (details.focalPoint - _previousOffset);
      
      // Limit panning boundaries
      final maxOffset = 150.0 * (_scale - 1);
      _offset = Offset(
        newOffset.dx.clamp(-maxOffset, maxOffset),
        newOffset.dy.clamp(-maxOffset, maxOffset),
      );
      
      _previousOffset = details.focalPoint;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Interactive AR-like football field
          GestureDetector(
            onScaleStart: _onScaleStart,
            onScaleUpdate: _onScaleUpdate,
            child: Transform(
              transform: Matrix4.identity()
                ..scale(_scale)
                ..translate(_offset.dx, _offset.dy),
              alignment: FractionalOffset.center,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.center,
                    radius: 0.8,
                    colors: [
                      Color(0xFF1B5E20),
                      Color(0xFF0A0E21),
                    ],
                    stops: [0.1, 0.9],
                  ),
                ),
                child: Stack(
                  children: [
                    // Football field
                    AnimatedOpacity(
                      duration: const Duration(seconds: 1),
                      opacity: _showField ? 1.0 : 0.0,
                      child: CustomPaint(
                        painter: FootballFieldPainter(),
                      ),
                    ),
                    
                    // Players
                    ..._players.map((player) {
                      return AnimatedOpacity(
                        duration: const Duration(milliseconds: 500),
                        opacity: _showPlayers ? 1.0 : 0.0,
                        child: _buildPlayer(player),
                      );
                    }).toList(),
                    
                    // Ball
                    Transform.translate(
                      offset: _ballPosition,
                      child: Transform.rotate(
                        angle: _ballRotation,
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
                                color: Colors.black.withOpacity(0.5),
                                blurRadius: 8,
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
                    
                    // AR tracking points
                    ..._trackingPoints.map((point) {
                      return _buildARTrackingPoint(point);
                    }).toList(),
                  ],
                ),
              ),
            ),
          ),
          
          // Onboarding content
          PageView(
            controller: _pageController,
            onPageChanged: (int page) {
              setState(() {
                _currentPage = page;
                // Reset zoom/pan when changing pages
                _scale = 1.0;
                _offset = Offset.zero;
              });
            },
            children: _onboardingData.map((data) {
              return _buildOnboardingPage(
                data['title'] as String,
                data['subtitle'] as String,
                data['color'] as Color,
              );
            }).toList(),
          ),
          
          // Page indicator
          Positioned(
            bottom: 30,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_onboardingData.length, (index) {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: _currentPage == index ? 24 : 12,
                  height: 12,
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    color: _currentPage == index 
                      ? Colors.greenAccent 
                      : Colors.white.withOpacity(0.4),
                  ),
                );
              }),
            ),
          ),
          
          // Start button
          if (_currentPage == _onboardingData.length - 1)
            Positioned(
              bottom: 80,
              left: 0,
              right: 0,
              child: Center(
                child: ElevatedButton(
                  onPressed: () {
                    // Start the AR experience
                  },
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
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildOnboardingPage(String title, String subtitle, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 42,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              height: 1.2,
              shadows: [
                Shadow(
                  blurRadius: 10,
                  color: Colors.black,
                  offset: Offset(2, 2),
                )
              ],
            ),
          ),
          const SizedBox(height: 20),
          Container(
            height: 5,
            width: 100,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5),
              color: color,
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.5),
                  blurRadius: 10,
                  spreadRadius: 2,
                )
              ],
            ),
          ),
          const SizedBox(height: 30),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w500,
              color: Colors.white.withOpacity(0.9),
              height: 1.5,
              shadows: const [
                Shadow(
                  blurRadius: 10,
                  color: Colors.black,
                )
              ],
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildPlayer(Player player) {
    return AnimatedPositioned(
      duration: const Duration(milliseconds: 100),
      left: player.position.dx,
      top: player.position.dy,
      child: Transform.rotate(
        angle: player.direction + pi/2,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: player.color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.4),
                blurRadius: 10,
                spreadRadius: 2,
              )
            ],
          ),
          child: const Icon(Icons.directions_run, color: Colors.white, size: 24),
        ),
      ),
    );
  }

  Widget _buildARTrackingPoint(ARTrackingPoint point) {
    return AnimatedPositioned(
      duration: const Duration(milliseconds: 100),
      left: point.position.dx,
      top: point.position.dy,
      child: Container(
        width: point.size,
        height: point.size,
        decoration: BoxDecoration(
          color: Colors.greenAccent.withOpacity(0.7),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.greenAccent.withOpacity(0.4),
              blurRadius: 10,
              spreadRadius: 2,
            )
          ],
        ),
      ),
    );
  }
}

class Player {
  int id;
  Offset position;
  Color color;
  double speed;
  double direction;

  Player({
    required this.id,
    required this.position,
    required this.color,
    required this.speed,
    required this.direction,
  });
}

class ARTrackingPoint {
  Offset position;
  double size;
  double speed;
  double direction = Random().nextDouble() * 2 * pi;

  ARTrackingPoint({
    required this.position,
    required this.size,
    required this.speed,
  });
}

class FootballFieldPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const fieldWidth = 300.0;
    const fieldHeight = 200.0;
    const lineWidth = 2.0;
    
    // Draw field background
    final fieldPaint = Paint()
      ..color = const Color(0xFF4CAF50)
      ..style = PaintingStyle.fill;
    
    final fieldRect = Rect.fromCenter(
      center: center,
      width: fieldWidth,
      height: fieldHeight,
    );
    canvas.drawRect(fieldRect, fieldPaint);
    
    // Draw field outline
    final outlinePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = lineWidth;
    
    canvas.drawRect(fieldRect, outlinePaint);
    
    // Draw center line
    canvas.drawLine(
      Offset(center.dx, center.dy - fieldHeight / 2),
      Offset(center.dx, center.dy + fieldHeight / 2),
      outlinePaint,
    );
    
    // Draw center circle
    canvas.drawCircle(
      center,
      30,
      outlinePaint,
    );
    
    // Draw center dot
    final centerDotPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 3, centerDotPaint);
    
    // Draw penalty areas
    _drawPenaltyArea(canvas, center, fieldWidth, fieldHeight, outlinePaint);
    
    // Draw goals
    _drawGoal(canvas, center, fieldWidth, fieldHeight, outlinePaint);
    
    // Draw grass details
    _drawGrassDetails(canvas, size, fieldRect);
  }
  
  void _drawPenaltyArea(Canvas canvas, Offset center, double width, double height, Paint paint) {
    // Left penalty area
    final leftPenaltyRect = Rect.fromCenter(
      center: Offset(center.dx - width/2 + 40, center.dy),
      width: 40,
      height: 100,
    );
    canvas.drawRect(leftPenaltyRect, paint);
    
    // Left penalty arc
    canvas.drawArc(
      Rect.fromCircle(center: Offset(center.dx - width/2 + 40, center.dy), radius: 35, ),
      degreesToRadians(110), 
      degreesToRadians(140), 
      false, 
      paint
    );
    
    // Right penalty area
    final rightPenaltyRect = Rect.fromCenter(
      center: Offset(center.dx + width/2 - 40, center.dy),
      width: 40,
      height: 100,
    );
    canvas.drawRect(rightPenaltyRect, paint);
    
    // Right penalty arc
    canvas.drawArc(
      Rect.fromCircle(center: Offset(center.dx + width/2 - 40, center.dy), radius: 35,),
      degreesToRadians(-70), 
      degreesToRadians(140), 
      false, 
      paint
    );
  }
  
  void _drawGoal(Canvas canvas, Offset center, double width, double height, Paint paint) {
    // Left goal
    final leftGoalRect = Rect.fromCenter(
      center: Offset(center.dx - width/2 - 5, center.dy),
      width: 10,
      height: 60,
    );
    canvas.drawRect(leftGoalRect, paint);
    
    // Right goal
    final rightGoalRect = Rect.fromCenter(
      center: Offset(center.dx + width/2 + 5, center.dy),
      width: 10,
      height: 60,
    );
    canvas.drawRect(rightGoalRect, paint);
  }
  
  void _drawGrassDetails(Canvas canvas, Size size, Rect fieldRect) {
    final grassPaint = Paint()
      ..color = const Color(0xFF388E3C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    
    // Draw grass lines
    for (double i = fieldRect.top + 10; i < fieldRect.bottom; i += 15) {
      canvas.drawLine(
        Offset(fieldRect.left, i),
        Offset(fieldRect.right, i),
        grassPaint,
      );
    }
    
    // Draw random grass blades
    final rng = Random();
    for (int i = 0; i < 100; i++) {
      final x = fieldRect.left + rng.nextDouble() * fieldRect.width;
      final y = fieldRect.top + rng.nextDouble() * fieldRect.height;
      
      canvas.drawLine(
        Offset(x, y),
        Offset(x - 3 + rng.nextDouble() * 6, y - 5 - rng.nextDouble() * 5),
        grassPaint,
      );
    }
  }
  
  double degreesToRadians(double degrees) {
    return degrees * pi / 180;
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}