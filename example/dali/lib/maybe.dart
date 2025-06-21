import 'package:flutter/material.dart';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dali/l.dart';



class FootballARApp extends StatefulWidget {
  const FootballARApp({super.key});

  @override
  State<FootballARApp> createState() => _FootballARAppState();
}

class _FootballARAppState extends State<FootballARApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Football AR Experience',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: const Color(0xFF0A0E21),
        textTheme: GoogleFonts.poppinsTextTheme(),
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

class _ARFootballOnboardingState extends State<ARFootballOnboarding> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  double _scale = 1.0;
  double _previousScale = 1.0;
  Offset _offset = Offset.zero;
  Offset _previousOffset = Offset.zero;

  final List<Map<String, dynamic>> _onboardingData = [
    {
      "title": "Experience Football in AR",
      "subtitle": "Bring the stadium to your living room with augmented reality",
      "color": Color(0xFF1A237E),
    },
    {
      "title": "Virtual Match Analysis",
      "subtitle": "Analyze player positions and tactics in real-time 3D",
      "color": Color(0xFF01579B),
    },
    {
      "title": "Interactive Training",
      "subtitle": "Practice skills with virtual players and targets",
      "color": Color(0xFF004D40),
    },
  ];

  @override
  void dispose() {
    _pageController.dispose();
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
          _buildInteractiveField(),
          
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
                return Container(
                  width: 12,
                  height: 12,
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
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
Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const LoginScreen()),
          );                  },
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
                  child: Text(
                    "START AR EXPERIENCE",
                    style: GoogleFonts.poppins(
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

  Widget _buildInteractiveField() {
    return GestureDetector(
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
              Positioned(
                top: 0,
                bottom: 0,
                left: 0,
                right: 0,
                child: CustomPaint(
                  painter: FootballFieldPainter(),
                ),
              ),
              
              // Players
              _buildPlayer(Offset(-100, -50)), // Player 1
              _buildPlayer(Offset(100, 30)),   // Player 2
              _buildPlayer(Offset(0, 80),  )  , // Player 3
              _buildPlayer(Offset(-50, -80) ) , // Player 4
              _buildPlayer(Offset(150, -60), ) ,// Player 5
              
              // Ball
              Positioned(
                left: 0,
                top: 0,
                child: Transform.translate(
                  offset: Offset(50 * sin(DateTime.now().millisecondsSinceEpoch / 500),0),
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black54,
                          blurRadius: 5,
                          spreadRadius: 1,
                        )
                      ],
                    ),
                  ),
                ),
              ),
              
              // AR tracking points
              _buildARTrackingPoint(Offset(-150, -100)),
              _buildARTrackingPoint(Offset(120, 80)),
              _buildARTrackingPoint(Offset(180, -70)),
              _buildARTrackingPoint(Offset(-180, 90)),
            ],
          ),
        ),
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
            style: GoogleFonts.poppins(
              fontSize: 42,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            height: 5,
            width: 100,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5),
              color: color,
            ),
          ),
          const SizedBox(height: 30),
          Text(
            subtitle,
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.w500,
              color: Colors.white.withOpacity(0.9),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildPlayer(Offset position) {
    return Positioned(
      left: position.dx,
      top: position.dy,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: const Color(0xFF2196F3),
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
        child: const Icon(Icons.person, color: Colors.white, size: 20),
      ),
    );
  }

  Widget _buildARTrackingPoint(Offset position) {
    return Positioned(
      left: position.dx,
      top: position.dy,
      child: Container(
        width: 12,
        height: 12,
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
    
    // Draw penalty areas
    _drawPenaltyArea(canvas, center, fieldWidth, fieldHeight, outlinePaint);
    
    // Draw goals
    _drawGoal(canvas, center, fieldWidth, fieldHeight, outlinePaint);
  }
  
  void _drawPenaltyArea(Canvas canvas, Offset center, double width, double height, Paint paint) {
    // Left penalty area
    final leftPenaltyRect = Rect.fromCenter(
      center: Offset(center.dx - width/2 + 40, center.dy),
      width: 40,
      height: 100,
    );
    canvas.drawRect(leftPenaltyRect, paint);
    
    // Right penalty area
    final rightPenaltyRect = Rect.fromCenter(
      center: Offset(center.dx + width/2 - 40, center.dy),
      width: 40,
      height: 100,
    );
    canvas.drawRect(rightPenaltyRect, paint);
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

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}