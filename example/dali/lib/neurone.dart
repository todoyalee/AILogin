import 'package:flutter/material.dart';
import 'dart:math';


class NeuronOnboardingApp extends StatelessWidget {
  const NeuronOnboardingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Neuron Onboarding',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.amber,
        scaffoldBackgroundColor: const Color(0xFF0A0E21),
        fontFamily: 'Poppins',
      ),
      home: const NeuronOnboardingScreen(),
    );
  }
}

class NeuronOnboardingScreen extends StatefulWidget {
  const NeuronOnboardingScreen({super.key});

  @override
  _NeuronOnboardingScreenState createState() => _NeuronOnboardingScreenState();
}

class _NeuronOnboardingScreenState extends State<NeuronOnboardingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  int _currentPage = 0;
  final PageController _pageController = PageController();

  final List<Map<String, dynamic>> _onboardingData = [
    {
      "title": "AI Tactical analysis",
      "subtitle": "Discover our innovative solutions",
      "color": Color(0xFF9C27B0),
      "icon": Icons.lightbulb_outline,
    },
    {
      "title": "FIXING PLAYERS POSITIONS",
      "subtitle": "Experience the future of intelligent systems",
      "color": Color(0xFF2196F3),
      "icon": Icons.language,
    },
    {
      "title": "Great Matchs",
      "subtitle": "Transform ideas into intelligent solutions",
      "color": Color(0xFF00BCD4),
      "icon": Icons.bolt,
    },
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
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Neuron animation background
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return CustomPaint(
                size: Size.infinite,
                painter: NeuronPainter(_controller.value),
              );
            },
          ),
          
          // Content overlay
          PageView(
            controller: _pageController,
            onPageChanged: (int page) {
              setState(() {
                _currentPage = page;
              });
            },
            children: _onboardingData.map((data) {
              return _buildOnboardingPage(
                data['title'] as String,
                data['subtitle'] as String,
                data['color'] as Color,
                data['icon'] as IconData,
              );
            }).toList(),
          ),
          
          // Page indicator
          Positioned(
            bottom: 120,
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
                      ? _onboardingData[index]['color'] as Color
                      : Colors.white.withOpacity(0.4),
                  ),
                );
              }),
            ),
          ),
          
          // Start button
          if (_currentPage == _onboardingData.length - 1)
            Positioned(
              bottom: 40,
              left: 0,
              right: 0,
              child: Center(
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6200EA),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 10,
                    shadowColor: Colors.amber.withOpacity(0.5),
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
  }

  Widget _buildOnboardingPage(String title, String subtitle, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              shape: BoxShape.circle,
              border: Border.all(color: color, width: 2),
            ),
            child: Icon(
              icon,
              size: 40,
              color: color,
            ),
          ),
          const SizedBox(height: 40),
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
        ],
      ),
    );
  }
}

class NeuronPainter extends CustomPainter {
  final double animationValue;

  NeuronPainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()
      ..color = Colors.amber.withOpacity(0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    // Create neuron nodes
    final nodes = <Offset>[];
    final random = Random(42); // Fixed seed for consistent pattern

    // Create a grid of nodes with some randomness
    for (double x = 0; x < size.width; x += 80) {
      for (double y = 0; y < size.height; y += 80) {
        final offset = Offset(
          x + random.nextDouble() * 40 - 20,
          y + random.nextDouble() * 40 - 20,
        );
        nodes.add(offset);
      }
    }

    // Draw connections between nodes
    for (final node in nodes) {
      for (final other in nodes) {
        final distance = (node - other).distance;
        if (distance > 0 && distance < 150) {
          // Create a pulsing effect along the connection
          final progress = (animationValue * 2 * pi) % (2 * pi);
          final signalProgress = (progress * 2) % 1.0;
          final start = node;
          final end = other;

          // Draw the base connection
          paint.color = Colors.amber.withOpacity(0.05);
          paint.strokeWidth = 0.8;
          canvas.drawLine(start, end, paint);

          // Draw the traveling signal
          if (distance > 50) {
            final signalPos = Offset.lerp(
              start,
              end,
              signalProgress,
            )!;

            // Draw the signal head
            final signalPaint = Paint()
              ..color = Colors.amber
              ..style = PaintingStyle.fill;
            canvas.drawCircle(signalPos, 3, signalPaint);

            // Draw the signal trail
            final gradient = RadialGradient(
              colors: [
                Colors.amber.withOpacity(0.8),
                Colors.amber.withOpacity(0.1),
              ],
            );
            final trailPaint = Paint()
              ..shader = gradient.createShader(Rect.fromCircle(
                center: signalPos,
                radius: 15,
              ));
            canvas.drawCircle(signalPos, 15, trailPaint);
          }
        }
      }
    }

    // Draw neuron nodes with pulsing effect
    for (final node in nodes) {
      // Pulsing effect
      final pulse = sin(animationValue * 2 * pi + node.dx * 0.01) * 0.5 + 0.5;
      final radius = 3.0 + pulse * 3;

      // Draw glow
      final gradient = RadialGradient(
        colors: [
          Colors.amber.withOpacity(0.8),
          Colors.amber.withOpacity(0.1),
        ],
      );
      final glowPaint = Paint()
        ..shader = gradient.createShader(Rect.fromCircle(
          center: node,
          radius: radius * 3,
        ));
      canvas.drawCircle(node, radius * 3, glowPaint);

      // Draw node
      final nodePaint = Paint()
        ..color = Colors.amber
        ..style = PaintingStyle.fill;
      canvas.drawCircle(node, radius, nodePaint);
    }
  }

  @override
  bool shouldRepaint(NeuronPainter oldDelegate) => true;
}