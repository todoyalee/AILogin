import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:vector_math/vector_math_64.dart' as vector;
import 'package:dali/l.dart';

class Football3DOnboarding extends StatefulWidget {
  const   Football3DOnboarding({Key? key}) : super(key: key);

  @override
  _Football3DOnboardingState createState() => _Football3DOnboardingState();
}

class _Football3DOnboardingState extends State<Football3DOnboarding>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotationAnimation;
  late Animation<Color?> _bgAnimation;
  late Animation<double> _textAnimation;
  int _currentPage = 0;
  final int _totalPages = 3;

  final List<Map<String, dynamic>> _pages = [
    {
      "title": "TACTICAL MASTERY",
      "subtitle": "Analyze matches with AI-powered insights",
      "description": "Get real-time statistics and predictive analysis during live games",
      "color": Colors.blue,
      "icon": Icons.analytics,
    },
    {
      "title": "PLAYER PERFORMANCE",
      "subtitle": "Track individual player metrics",
      "description": "Monitor fitness, form, and potential with advanced algorithms",
      "color": Colors.green,
      "icon": Icons.people,
    },
    {
      "title": "MATCH PREDICTION",
      "subtitle": "Forecast game outcomes",
      "description": "Predict results with 92% accuracy using historical data",
      "color": Colors.amber,
      "icon": Icons.timeline,
    },
    
  ];
  

  @override
  void initState() {
    super.initState();
    
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();
    
    _scaleAnimation = TweenSequence<double>(
      [
        TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.2), weight: 1),
        TweenSequenceItem(tween: Tween(begin: 1.2, end: 1.0), weight: 1),
      ],
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
    
    _rotationAnimation = Tween<double>(begin: 0, end: 2 * 3.14).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.linear,
      ),
    );
    
    _bgAnimation = ColorTween(
      begin: const Color(0xFF0A0E21),
      end: Colors.grey,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.5, curve: Curves.easeInOut),
    ));
    
    _textAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.6, 1.0, curve: Curves.easeOut),
      ),
    );
    
    // Auto-advance pages
    _controller.addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
           setState(() => _currentPage = (_currentPage + 1) % _totalPages);

        _controller.reset();
        _controller.forward();
      }
    });
    
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
  void _skipOnboarding() {
  _controller.stop(); // Stop the auto-advance animation
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (context) => const LoginScreen()),
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Stack(
            children: [

              Positioned(
  top: MediaQuery.of(context).padding.top + 20,
  right: 20,
  child: TextButton(
    onPressed: () => _skipOnboarding(),
    child: const Text(
      "SKIP",
      style: TextStyle(
        color: Colors.white70,
        fontSize: 16,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.1,
      ),
    ),
  ),
),
              // Animated background
              _buildAnimatedBackground(),
              
              // Central 3D football
              _build3DFootball(),
              
              // Feature content
              _buildFeatureContent(),
              
              // Page indicators
              _buildPageIndicators(),
              
              // Navigation button
              _buildNavigationButton(),

              // Inside the Stack children:

            ],
          );
        },
      ),
    );
  }

  Widget _buildAnimatedBackground() {
    return Positioned.fill(
      child: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.5,
            colors: [
              _bgAnimation.value!,
              _bgAnimation.value!.withOpacity(0.7),
              Colors.black,
            ],
            stops: const [0.1, 0.5, 1.0],
          ),
        ),
        child: CustomPaint(
          painter: _PitchPainter(animationValue: _controller.value),
        ),
      ),
    );
  }

  Widget _build3DFootball() {
    return Center(
      child: Transform(
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.001) // Perspective
          ..rotateX(_controller.value * 0.5)
          ..rotateY(_rotationAnimation.value)
          ..scale(_scaleAnimation.value),
        alignment: FractionalOffset.center,
        child: Container(
          width: 200,
          height: 200,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                Colors.white,
                Colors.grey.shade800,
              ],
              stops: const [0.1, 1.1],
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.8),
                blurRadius: 30,
                spreadRadius: 10,
              )
            ],
          ),
          child: CustomPaint(
            painter: _FootballPatternPainter(
              rotation: _rotationAnimation.value,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureContent() {
    final feature = _pages[_currentPage];
    return Positioned(
      bottom: 150,
      left: 0,
      right: 0,
      child: FadeTransition(
        opacity: _textAnimation,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Column(
            children: [
              Text(
                feature["title"],
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1.5,
                  shadows: [
                    Shadow(
                      blurRadius: 10,
                      color: Colors.black,
                      offset: Offset(2, 2),
                      ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 15),
              Text(
                feature["subtitle"],
                style: TextStyle(
                  fontSize: 20,
                  color: feature["color"],
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      feature["icon"],
                      size: 40,
                      color: feature["color"],
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Text(
                        feature["description"],
                        style: const TextStyle(
                          fontSize: 18,
                          color: Colors.white,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPageIndicators() {
    return Positioned(
      bottom: 100,
      left: 0,
      right: 0,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(_totalPages, (index) {
          return AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: _currentPage == index ? 30 : 10,
            height: 10,
            margin: const EdgeInsets.symmetric(horizontal: 5),
            decoration: BoxDecoration(
              color: _currentPage == index 
                  ? _pages[index]["color"] 
                  : Colors.white.withOpacity(0.5),
              borderRadius: BorderRadius.circular(5),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildNavigationButton() {
    return Positioned(
      bottom: 40,
      left: 0,
      right: 0,
      child: Center(
        child: ElevatedButton(
          onPressed: () {
 Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                );          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFFFD700),
            foregroundColor: Colors.black,
            shape: StadiumBorder(),
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
            elevation: 10,
            shadowColor: Colors.black.withOpacity(0.5),
          ),
          child: const Text(
            "GET STARTED",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}

class _PitchPainter extends CustomPainter {
  final double animationValue;

  _PitchPainter({required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.green.withOpacity(0.2 * animationValue)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    
    // Draw center circle
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      80 * animationValue,
      paint,
    );
    
    // Draw center line
    canvas.drawLine(
      Offset(size.width / 2, size.height * 0.2),
      Offset(size.width / 2, size.height * 0.8),
      paint,
    );
    
    // Draw penalty areas
    final penaltyWidth = size.width * 0.25;
    final penaltyHeight = size.height * 0.3;
    final penaltyTop = (size.height - penaltyHeight) / 2;
    
    // Left penalty area
    canvas.drawRect(
      Rect.fromLTWH(0, penaltyTop, penaltyWidth, penaltyHeight),
      paint,
    );
    
    // Right penalty area
    canvas.drawRect(
      Rect.fromLTWH(size.width - penaltyWidth, penaltyTop, penaltyWidth, penaltyHeight),
      paint,
    );
    
    // Draw grass pattern
    final grassPaint = Paint()
      ..color = Colors.green.withOpacity(0.05 * animationValue)
      ..style = PaintingStyle.fill;
    
    final gridSize = 30.0;
    for (double x = 0; x < size.width; x += gridSize) {
      for (double y = 0; y < size.height; y += gridSize) {
        if ((x / gridSize + y / gridSize) % 2 == 0) {
          canvas.drawRect(
            Rect.fromLTWH(x, y, gridSize, gridSize),
            grassPaint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _FootballPatternPainter extends CustomPainter {
  final double rotation;

  _FootballPatternPainter({required this.rotation});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    
    // Draw pentagons (black)
    final blackPaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.fill;
    
    // Draw hexagons (white)
    final whitePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    
    // Draw football pattern
    final pentagonPoints = 5;
    const pentagonRadius = 15.0;
    final pentagonAngle = (2 * 3.14) / pentagonPoints;
    
    // Create pentagons in a circle
    final pentagonCenters = [
      Offset(center.dx, center.dy - radius * 0.3),
      Offset(center.dx + radius * 0.28, center.dy - radius * 0.09),
      Offset(center.dx + radius * 0.18, center.dy + radius * 0.24),
      Offset(center.dx - radius * 0.18, center.dy + radius * 0.24),
      Offset(center.dx - radius * 0.28, center.dy - radius * 0.09),
    ];
    
    for (final pentagonCenter in pentagonCenters) {
      final path = Path();
      for (int i = 0; i < pentagonPoints; i++) {
        final angle = pentagonAngle * i + rotation;
        final x = pentagonCenter.dx + pentagonRadius * angle;
        final y = pentagonCenter.dy + pentagonRadius * angle;
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      path.close();
      canvas.drawPath(path, blackPaint);
    }
    
    // Draw hexagons around pentagons
    final hexagonRadius = pentagonRadius;
    const hexagonPoints = 6;
    final hexagonAngle = (2 * 3.14) / hexagonPoints;
    
    for (final pentagonCenter in pentagonCenters) {
      for (int i = 0; i < pentagonPoints; i++) {
        final angle = pentagonAngle * i + rotation;
        final hexCenter = Offset(
          pentagonCenter.dx + 2.0 * hexagonRadius * angle,
          pentagonCenter.dy + 2.0 * hexagonRadius * angle,
        );
        
        final path = Path();
        for (int j = 0; j < hexagonPoints; j++) {
          final hexAngle = hexagonAngle * j + rotation;
          final x = hexCenter.dx + hexagonRadius * hexAngle;
          final y = hexCenter.dy + hexagonRadius * hexAngle;
          if (j == 0) {
            path.moveTo(x, y);
          } else {
            path.lineTo(x, y);
          }
        }
        path.close();
        canvas.drawPath(path, whitePaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

void main() {
  runApp(
    MaterialApp(
      home: Scaffold(
        body: Football3DOnboarding(),
      ),
      debugShowCheckedModeBanner: false,
    ),
  );
}