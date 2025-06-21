import 'dart:math';

import 'package:flutter/material.dart';
import 'package:vector_math/vector_math.dart' as math;
import 'package:dali/l.dart';

class FeatureShowcase extends StatefulWidget {
  const FeatureShowcase({Key? key}) : super(key: key);

  @override
  _FeatureShowcaseState createState() => _FeatureShowcaseState();
}

class _FeatureShowcaseState extends State<FeatureShowcase> 
    with TickerProviderStateMixin {
  late AnimationController _ballController;
  late Animation<double> _bounceAnimation;
  late Animation<double> _spinAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<Color?> _bgColorAnimation;
  late AnimationController _featureController;
  int _currentFeature = 0;
  final List<Feature> _features = [
    Feature(
      title: "Real-time Match Analysis",
      description: "Get live stats and insights during games",
      icon: Icons.analytics,
      color: Colors.blue,
    ),
    Feature(
      title: "Player Performance Tracking",
      description: "Monitor individual player stats and progress",
      icon: Icons.people,
      color: Colors.green,
    ),
    Feature(
      title: "Tactical Play Creator",
      description: "Design and share custom formations and strategies",
      icon: Icons.draw,
      color: Colors.amber,
    ),
    Feature(
      title: "Match Highlights Generator",
      description: "Automatically create highlight reels from your games",
      icon: Icons.videocam,
      color: Colors.red,
    ),
  ];

  @override
  void initState() {
    super.initState();
    
    _ballController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    
    _featureController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
    
    _bounceAnimation = Tween<double>(begin: 0, end: -30).animate(
      CurvedAnimation(
        parent: _ballController,
        curve: Curves.easeInOut,
      ),
    );
    
    _spinAnimation = Tween<double>(begin: 0, end: 2).animate(
      CurvedAnimation(
        parent: _ballController,
        curve: Curves.linear,
      ),
    );
    
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _ballController,
        curve: Curves.easeInOut,
      ),
    );
    
    _bgColorAnimation = ColorTween(
      begin: const Color(0xFF121212),
      end: const Color(0xFF1E5631),
    ).animate(_ballController);
    
    // Cycle through features every 4 seconds
    _featureController.addListener(() {
      if (_featureController.isCompleted) {
        setState(() {
          _currentFeature = (_currentFeature + 1) % _features.length;
        });
        _featureController.reset();
        _featureController.forward();
      }
    });
  }

  @override
  void dispose() {
    _ballController.dispose();
    _featureController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ballController,
      builder: (context, child) {
        return Scaffold(
          backgroundColor: _bgColorAnimation.value,
          body: Stack(
            children: [
              // Stadium background with animated players
              _buildAnimatedStadium(),
              
              // Central football animation with feature showcase
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Animated football
                    _buildAnimatedFootball(),
                    const SizedBox(height: 40),
                    
                    // Feature showcase
                    _buildFeatureCard(),
                  ],
                ),
              ),
              
              // Navigation controls
              Positioned(
                bottom: 40,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (int i = 0; i < _features.length; i++)
                      Container(
  width: 16,
  height: 16,
  margin: const EdgeInsets.symmetric(horizontal: 8),
  decoration: BoxDecoration(
    shape: BoxShape.circle,
    color: _currentFeature == i 
        ? const Color(0xFFE91E63)  // Current position - vibrant pink
        : const Color(0xFF4CAF50).withOpacity(0.6),  // Inactive - grass green
    boxShadow: [
      if(_currentFeature == i)
        BoxShadow(
          color: Colors.yellow.withOpacity(0.8),
          spreadRadius: 2,
          blurRadius: 6,
          offset: const Offset(0, 1),
        )
    ],
    border: _currentFeature == i
        ? Border.all(color: Colors.white, width: 2)
        : Border.all(color: const Color(0xFFFFC107), width: 1),  // Golden border
  ),
  child: Center(
    child: Text(
      '${i + 1}',
      style: TextStyle(
        fontSize: 9,
        fontWeight: FontWeight.bold,
        color: _currentFeature == i
            ? Colors.white  // White text for current
            : Colors.black.withOpacity(0.7),
      ),
    ),
  ),
),
                  ],
                ),
              ),
              
              // Get Started button
              Positioned(
                bottom: 100,
                left: 0,
                right: 0,
                child: Center(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const LoginScreen()),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFFD700),
                      foregroundColor: Colors.black,
                      shape: StadiumBorder(),
                      padding: const EdgeInsets.symmetric(
                        vertical: 16, horizontal: 48),
                      elevation: 8,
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
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAnimatedFootball() {
    return AnimatedBuilder(
      animation: _ballController,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Transform.translate(
            offset: Offset(0, _bounceAnimation.value),
            child: Transform.rotate(
              angle: _spinAnimation.value * 3.14,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.4),
                      blurRadius: 20,
                      spreadRadius: 5,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.sports_soccer,
                  size: 120,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFeatureCard() {
    final feature = _features[_currentFeature];
    
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 800),
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.5),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutBack,
            )),
            child: child,
          ),
        );
      },
      child: Container(
        key: ValueKey<int>(_currentFeature),
        width: MediaQuery.of(context).size.width * 0.8,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: feature.color.withOpacity(0.3),
              blurRadius: 30,
              spreadRadius: 5,
            )
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              feature.icon,
              size: 48,
              color: feature.color,
            ),
            const SizedBox(height: 20),
            Text(
              feature.title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: feature.color,
                letterSpacing: 1.1,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              feature.description,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                color: Colors.black87,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimatedStadium() {
    return Positioned.fill(
      child: AnimatedBuilder(
        animation: _ballController,
        builder: (context, child) {
          return CustomPaint(
            painter: _StadiumPainter(
              animationValue: _ballController.value,
              featureIndex: _currentFeature,
            ),
          );
        },
      ),
    );
  }
}

class _StadiumPainter extends CustomPainter {
  final double animationValue;
  final int featureIndex;

  _StadiumPainter({required this.animationValue, required this.featureIndex});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.1 * animationValue)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    // Draw center circle
    canvas.drawCircle(
      Offset(size.width/2, size.height/2),
      100 * animationValue,
      paint,
    );
    
    // Draw halfway line
    canvas.drawLine(
      Offset(size.width/2, size.height * 0.2),
      Offset(size.width/2, size.height * 0.8),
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
    
    // Draw animated players that move based on feature
    _drawPlayers(canvas, size, featureIndex);
  }

  void _drawPlayers(Canvas canvas, Size size, int featureIndex) {
    final playerPaint = Paint()
      ..style = PaintingStyle.fill;
    
    // Different player positions for different features
    switch (featureIndex) {
      case 0: // Match Analysis
        playerPaint.color = Colors.blue.withOpacity(0.7 * animationValue);
        canvas.drawCircle(Offset(size.width * 0.4, size.height * 0.4), 12, playerPaint);
        canvas.drawCircle(Offset(size.width * 0.6, size.height * 0.4), 12, playerPaint);
        canvas.drawCircle(Offset(size.width * 0.5, size.height * 0.6), 12, playerPaint);
        break;
        
      case 1: // Player Stats
        playerPaint.color = Colors.green.withOpacity(0.7 * animationValue);
        canvas.drawCircle(Offset(size.width * 0.3, size.height * 0.5), 14, playerPaint);
        canvas.drawCircle(Offset(size.width * 0.7, size.height * 0.5), 14, playerPaint);
        canvas.drawCircle(Offset(size.width * 0.5, size.height * 0.3), 14, playerPaint);
        canvas.drawCircle(Offset(size.width * 0.5, size.height * 0.7), 14, playerPaint);
        break;
        
      case 2: // Tactical Play
        playerPaint.color = Colors.amber.withOpacity(0.7 * animationValue);
        // Formation 4-4-2
        canvas.drawCircle(Offset(size.width * 0.3, size.height * 0.2), 10, playerPaint);
        canvas.drawCircle(Offset(size.width * 0.7, size.height * 0.2), 10, playerPaint);
        canvas.drawCircle(Offset(size.width * 0.2, size.height * 0.4), 10, playerPaint);
        canvas.drawCircle(Offset(size.width * 0.5, size.height * 0.4), 10, playerPaint);
        canvas.drawCircle(Offset(size.width * 0.8, size.height * 0.4), 10, playerPaint);
        canvas.drawCircle(Offset(size.width * 0.3, size.height * 0.6), 10, playerPaint);
        canvas.drawCircle(Offset(size.width * 0.7, size.height * 0.6), 10, playerPaint);
        canvas.drawCircle(Offset(size.width * 0.4, size.height * 0.8), 10, playerPaint);
        canvas.drawCircle(Offset(size.width * 0.6, size.height * 0.8), 10, playerPaint);
        break;
        
      case 3: // Highlights
        playerPaint.color = Colors.red.withOpacity(0.7 * animationValue);
        canvas.drawCircle(Offset(size.width * 0.4, size.height * 0.3), 12, playerPaint);
        canvas.drawCircle(Offset(size.width * 0.6, size.height * 0.3), 12, playerPaint);
        canvas.drawCircle(Offset(size.width * 0.5, size.height * 0.5), 12, playerPaint);
        canvas.drawCircle(Offset(size.width * 0.3, size.height * 0.7), 12, playerPaint);
        canvas.drawCircle(Offset(size.width * 0.7, size.height * 0.7), 12, playerPaint);
        break;
    }
    
    // Draw moving ball
    final ballPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    
    final ballX = size.width * (0.5 + 0.3 * (animationValue * 3.14* 2));
    final ballY = size.height * (0.5 + 0.2 *(animationValue * 3.14* 2));
    
    canvas.drawCircle(Offset(ballX, ballY), 8, ballPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class Feature {
  final String title;
  final String description;
  final IconData icon;
  final Color color;

  Feature({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
  });
}