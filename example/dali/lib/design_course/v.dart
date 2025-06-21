import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart' show timeDilation;
import 'package:vector_math/vector_math_64.dart' as math;

class FeatureSelectionScreen extends StatefulWidget {
  const FeatureSelectionScreen({Key? key}) : super(key: key);

  @override
  _FeatureSelectionScreenState createState() => _FeatureSelectionScreenState();
}

class _FeatureSelectionScreenState extends State<FeatureSelectionScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<Color?> _bgAnimation;

  final List<AIFeature> _features = [
    AIFeature(
      title: "Tactical Genius AI",
      description: "Real-time match analysis with predictive insights",
      icon: Icons.analytics,
      color: Colors.blue,
      gradient: [Color(0xFF2196F3), Color(0xFF64B5F6)],
    ),
    AIFeature(
      title: "Player Scout Pro",
      description: "AI-powered talent discovery with performance metrics",
      icon: Icons.search,
      color: Colors.green,
      gradient: [Color(0xFF4CAF50), Color(0xFF81C784)],
    ),
    AIFeature(
      title: "Virtual Training Coach",
      description: "Personalized training programs with motion tracking",
      icon: Icons.directions_run,
      color: Colors.amber,
      gradient: [Color(0xFFFFC107), Color(0xFFFFD54F)],
    ),
    AIFeature(
      title: "Match Predictor",
      description: "Win probability forecasts based on historical data",
      icon: Icons.timeline,
      color: Colors.purple,
      gradient: [Color(0xFF9C27B0), Color(0xFFBA68C8)],
    ),
    AIFeature(
      title: "Injury Prevention",
      description: "AI health monitoring and risk assessment",
      icon: Icons.healing,
      color: Colors.red,
      gradient: [Color(0xFFF44336), Color(0xFFEF9A9A)],
    ),
    AIFeature(
      title: "Set Piece Master",
      description: "Optimized set piece strategies and simulations",
      icon: Icons.sports_soccer,
      color: Colors.teal,
      gradient: [Color(0xFF009688), Color(0xFF4DB6AC)],
    ),
  ];

  @override
  void initState() {
    super.initState();
    timeDilation = 1.5; // Slow down animations for cinematic effect
    
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    
    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    );
    
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    );
    
    _bgAnimation = ColorTween(
      begin: const Color(0xFF121212),
      end: const Color(0xFF1A237E),
    ).animate(_controller);
    
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    timeDilation = 1.0; // Reset animation speed
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Scaffold(
          backgroundColor: _bgAnimation.value,
          body: SafeArea(
            child: Stack(
              children: [
                // Background elements
                _buildAnimatedBackground(),
                
                // Header
                _buildHeader(),
                
                // Feature grid
                _buildFeatureGrid(),
                
                // Footer
                _buildFooter(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAnimatedBackground() {
    return Positioned.fill(
      child: CustomPaint(
        painter: _HolographicGridPainter(
          animationValue: _controller.value,
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Positioned(
      top: 20,
      left: 0,
      right: 0,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: Column(
            children: [
              Text(
                "AI Football Intelligence",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1.5,
                  shadows: [
                    Shadow(
                      blurRadius: 10,
                      color: Colors.blue.withOpacity(0.7),
                      offset: const Offset(0, 2),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Select an AI-powered feature to enhance your game",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureGrid() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 80),
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 24,
            mainAxisSpacing: 24,
            childAspectRatio: 0.9,
          ),
          itemCount: _features.length,
          itemBuilder: (context, index) {
            return _buildFeatureCard(_features[index]);
          },
        ),
      ),
    );
  }

  Widget _buildFeatureCard(AIFeature feature) {
    return AnimatedFeatureCard(
      feature: feature,
      controller: _controller,
      delay: 1 * 0.1,
    );
  }

  Widget _buildFooter() {
    return Positioned(
      bottom: 30,
      left: 0,
      right: 0,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Column(
          children: [
            const Text(
              "Tap any feature to activate",
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 10),
            AnimatedContainer(
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeInOut,
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.blueAccent,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AnimatedFeatureCard extends StatefulWidget {
  final AIFeature feature;
  final AnimationController controller;
  final double delay;

  const AnimatedFeatureCard({
    Key? key,
    required this.feature,
    required this.controller,
    this.delay = 0.0,
  }) : super(key: key);

  @override
  _AnimatedFeatureCardState createState() => _AnimatedFeatureCardState();
}

class _AnimatedFeatureCardState extends State<AnimatedFeatureCard>     with SingleTickerProviderStateMixin {  // Add this mixin

  late Animation<double> _cardAnimation;
  late Animation<double> _hoverAnimation;
  late AnimationController _hoverController;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    
    // Card entrance animation
    _cardAnimation = CurvedAnimation(
      parent: widget.controller,
      curve: Interval(widget.delay, 1.0, curve: Curves.elasticOut),
    );
    
    // Hover animation
    _hoverController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    
    _hoverAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _hoverController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _hoverController.dispose();
    super.dispose();
  }

  void _onCardHover(bool isHovered) {
    setState(() => _isHovered = isHovered);
    if (isHovered) {
      _hoverController.forward();
    } else {
      _hoverController.reverse();
    }
  }

  void _showFeaturePopup() {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      barrierColor: Colors.black.withOpacity(0.7),
      transitionDuration: const Duration(milliseconds: 600),
      pageBuilder: (context, animation, secondaryAnimation) {
        return FeaturePopup(feature: widget.feature);
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return ScaleTransition(
          scale: CurvedAnimation(
            parent: animation,
            curve: Curves.elasticOut,
          ),
          child: FadeTransition(
            opacity: animation,
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => _onCardHover(true),
      onExit: (_) => _onCardHover(false),
      child: GestureDetector(
        onTap: _showFeaturePopup,
        child: ScaleTransition(
          scale: _cardAnimation,
          child: AnimatedBuilder(
            animation: _hoverAnimation,
            builder: (context, child) {
              final scale = 1.0 + _hoverAnimation.value * 0.1;
              final elevation = 8.0 + _hoverAnimation.value * 12.0;
              final rotation = _hoverAnimation.value * 0.05;
              
              return Transform(
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.001)
                  ..rotateX(rotation)
                  ..rotateY(rotation),
                alignment: FractionalOffset.center,
                child: Transform.scale(
                  scale: scale,
                  child: Card(
                    elevation: elevation,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                      ),
                    color: Colors.transparent,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: widget.feature.gradient,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: widget.feature.color.withOpacity(0.5),
                            blurRadius: 20,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Animated icon
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 500),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                widget.feature.icon,
                                size: 40,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              widget.feature.title,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 1.1,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              widget.feature.description,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white.withOpacity(0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class FeaturePopup extends StatelessWidget {
  final AIFeature feature;

  const FeaturePopup({Key? key, required this.feature}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(40),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              ...feature.gradient,
              Colors.black.withOpacity(0.8),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: feature.color.withOpacity(0.5),
              blurRadius: 40,
              spreadRadius: 10,
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Animated football icon
              RotationTransition(
                turns: const AlwaysStoppedAnimation(0.25),
                child: Icon(
                  Icons.sports_soccer,
                  size: 60,
                  color: Colors.white,
                ),
              ),
              
              const SizedBox(height: 20),
              
              Text(
                feature.title,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1.2,
                ),
              ),
              
              const SizedBox(height: 10),
              
              Text(
                feature.description,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.white.withOpacity(0.9),
                ),
              ),
              
              const SizedBox(height: 30),
              
              // Feature details
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "AI Capabilities:",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 10),
                    _FeatureDetail(text: "• Deep learning algorithms"),
                    _FeatureDetail(text: "• Real-time data processing"),
                    _FeatureDetail(text: "• Predictive analytics"),
                    _FeatureDetail(text: "• Computer vision integration"),
                  ],
                ),
              ),
              
              const SizedBox(height: 30),
              
              // Action buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white.withOpacity(0.2),
                      foregroundColor: Colors.white,
                      shape: StadiumBorder(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 30, vertical: 16),
                      elevation: 8,
                    ),
                    child: const Text("Back"),
                  ),
                  const SizedBox(width: 20),
                  ElevatedButton(
                    onPressed: () {
                      // Activate feature
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: feature.color,
                      foregroundColor: Colors.black,
                      shape: StadiumBorder(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 30, vertical: 16),
                      elevation: 12,
                      shadowColor: feature.color.withOpacity(0.5),
                    ),
                    child: const Text("Activate Feature"),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureDetail extends StatelessWidget {
  final String text;

  const _FeatureDetail({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: Colors.green, size: 16),
          const SizedBox(width: 8),
          Text(
            text,
            style: const TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

class _HolographicGridPainter extends CustomPainter {
  final double animationValue;

  _HolographicGridPainter({required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blue.withOpacity(0.03)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    // Draw grid lines
    final gridSize = 40.0;
    for (double x = 0; x < size.width; x += gridSize) {
      for (double y = 0; y < size.height; y += gridSize) {
        final offsetX = x + (animationValue * gridSize * 0.2);
        final offsetY = y + (animationValue * gridSize * 0.2);
        
        // Draw grid dots instead of lines for modern look
        canvas.drawCircle(
          Offset(offsetX, offsetY),
          1.0,
          paint..color = Colors.blue.withOpacity(0.1 * animationValue),
        );
      }
    }

    // Draw pulsing circles
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width * 0.8;
    final pulseRadius = maxRadius * (animationValue * 0.2 % 1.0);
    
    canvas.drawCircle(
      center,
      pulseRadius,
      paint
        ..style = PaintingStyle.stroke
        ..color = Colors.blue.withOpacity(0.05)
        ..strokeWidth = 2.0,
    );
    
    // Draw AI nodes
    final nodeCount = 6;
    for (int i = 0; i < nodeCount; i++) {
      final angle = (i * (2 * 3.14 / nodeCount)) + animationValue * 2;
      final distance = size.width * 0.3;
      final nodeCenter = Offset(
        center.dx + (angle) * distance,
        center.dy + (angle) * distance,
      );
      
      // Draw node
      canvas.drawCircle(
        nodeCenter,
        8.0,
        paint
          ..style = PaintingStyle.fill
          ..color = Colors.blue.withOpacity(0.2),
      );
      
      // Draw connection lines
      canvas.drawLine(
        center,
        nodeCenter,
        paint
          ..color = Colors.blue.withOpacity(0.1)
          ..strokeWidth = 1.0,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class AIFeature {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final List<Color> gradient;

  AIFeature({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.gradient,
  });
}