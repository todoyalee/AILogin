import 'package:flutter/material.dart';
import 'dart:math';
import 'dart:ui';


class NeuronOnboardingApp extends StatelessWidget {
  const NeuronOnboardingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Neural Onboarding',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        scaffoldBackgroundColor: const Color(0xFF050818),
        fontFamily: 'Inter',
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
      "title": "AI TACTICAL ANALYSIS",
      "subtitle": "ITS ALL ABOUT SMART TACTICS",
      "color": Color(0xFF7C4DFF),
    },
    {
      "title": "Matchs Predictions",
      "subtitle": "with IA you can predict the scores",
      "color": Color(0xFF00BCD4),
    },
    {
      "title": "Be there ",
      "subtitle": "Transforming Your Football Match",
      "color": Color(0xFF18FFFF),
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
                painter: KeystoneNeuronPainter(_controller.value),
              );
            },
          ),
          
          // Gradient overlay
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF050818).withOpacity(0.8),
                  const Color(0xFF050818).withOpacity(0.95),
                ],
              ),
            ),
          ),
          
          // Content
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
                      : Colors.white.withOpacity(0.3),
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
                    backgroundColor: const Color(0xFF7C4DFF),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 16,
                    shadowColor: const Color(0xFF7C4DFF).withOpacity(0.5),
                  ),
                  child: const Text(
                    "BEGIN NEURAL EXPERIENCE",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.1,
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Spacer(flex: 2),
          Text(
            title,
            style: TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.w800,
              color: color,
              height: 1.1,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 24),
          Container(
            height: 4,
            width: 120,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(2),
              color: color.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 32),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w400,
              color: Colors.white70,
              height: 1.6,
            ),
          ),
          const Spacer(flex: 3),
        ],
      ),
    );
  }
}

class KeystoneNeuronPainter extends CustomPainter {
  final double animationValue;
  final Random random = Random(42);
  final List<NeuronNode> nodes = [];
  final List<NeuronConnection> connections = [];

  KeystoneNeuronPainter(this.animationValue) {
    // Initialize nodes and connections only once
    if (nodes.isEmpty) {
      _initializeNodes();
      _createConnections();
    }
  }

  void _initializeNodes() {
    // Create main hub nodes
    for (int i = 0; i < 8; i++) {
      final angle = i * (2 * pi / 8);
      final distance = 0.4;
      nodes.add(NeuronNode(
        position: Offset(0.5 + distance * cos(angle), 0.5 + distance * sin(angle)),
        size: 4.0 + random.nextDouble() * 2.0,
      ));
    }
    
    // Create secondary nodes
    for (int i = 0; i < 30; i++) {
      nodes.add(NeuronNode(
        position: Offset(0.2 + random.nextDouble() * 0.6, 0.2 + random.nextDouble() * 0.6),
        size: 2.0 + random.nextDouble() * 3.0,
      ));
    }
    
    // Create outer nodes
    for (int i = 0; i < 20; i++) {
      final angle = random.nextDouble() * 2 * pi;
      final distance = 0.7 + random.nextDouble() * 0.2;
      nodes.add(NeuronNode(
        position: Offset(0.5 + distance * cos(angle), 0.5 + distance * sin(angle)),
        size: 1.0 + random.nextDouble() * 2.0,
      ));
    }
  }

  void _createConnections() {
    // Connect nodes with long, elegant connections
    for (final node in nodes) {
      // Find closest nodes to create long connections
      final closest = nodes
          .where((n) => n != node)
          .toList()
        ..sort((a, b) {
          final distA = (a.position - node.position).distance;
          final distB = (b.position - node.position).distance;
          return distA.compareTo(distB);
        });
      
      // Connect to 1-3 closest nodes
      final count = 1 + random.nextInt(3);
      for (int i = 0; i < min(count, closest.length); i++) {
        final target = closest[i];
        final dist = (node.position - target.position).distance;
        
        if (dist < 0.4) {
          connections.add(NeuronConnection(
            start: node.position,
            end: target.position,
            length: dist,
            speed: 0.5 + random.nextDouble() * 0.7,
            width: 0.6 + random.nextDouble() * 0.8,
          ));
        }
      }
      
      // Create some long-range connections
      if (random.nextDouble() < 0.3) {
        final distantNode = nodes[random.nextInt(nodes.length)];
        if (distantNode != node) {
          final dist = (node.position - distantNode.position).distance;
          if (dist > 0.3) {
            connections.add(NeuronConnection(
              start: node.position,
              end: distantNode.position,
              length: dist,
              speed: 0.3 + random.nextDouble() * 0.5,
              width: 0.4 + random.nextDouble() * 0.6,
            ));
          }
        }
      }
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    
    // Draw neuron connections
    for (final connection in connections) {
      _drawConnection(canvas, size, connection);
    }
    
    // Draw neuron nodes
    for (final node in nodes) {
      _drawNode(canvas, size, node);
    }
  }

  void _drawConnection(Canvas canvas, Size size, NeuronConnection connection) {
    final start = Offset(
      connection.start.dx * size.width,
      connection.start.dy * size.height,
    );
    final end = Offset(
      connection.end.dx * size.width,
      connection.end.dy * size.height,
    );
    
    // Draw the base connection
    final paint = Paint()
      ..color = const Color(0xFF3A3F8C).withOpacity(0.15)
      ..strokeWidth = connection.width
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    
    canvas.drawLine(start, end, paint);
    
    // Draw the traveling pulse
    final progress = (animationValue * connection.speed) % 1.0;
    final pulsePos = Offset.lerp(start, end, progress)!;
    
    // Draw pulse glow
    final gradient = RadialGradient(
      colors: [
        const Color(0xFF00BCD4).withOpacity(0.8),
        const Color(0xFF3A3F8C).withOpacity(0.1),
      ],
    );
    final glowPaint = Paint()
      ..shader = gradient.createShader(Rect.fromCircle(
        center: pulsePos,
        radius: 18,
      ));
    canvas.drawCircle(pulsePos, 18, glowPaint);
    
    // Draw pulse core
    final pulsePaint = Paint()
      ..color = const Color(0xFF18FFFF)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(pulsePos, 4, pulsePaint);
  }

  void _drawNode(Canvas canvas, Size size, NeuronNode node) {
    final position = Offset(
      node.position.dx * size.width,
      node.position.dy * size.height,
    );
    
    // Draw node glow
    final glowGradient = RadialGradient(
      colors: [
        const Color(0xFF7C4DFF).withOpacity(0.4),
        const Color(0xFF1A237E).withOpacity(0.01),
      ],
    );
    final glowPaint = Paint()
      ..shader = glowGradient.createShader(Rect.fromCircle(
        center: position,
        radius: node.size * 6,
      ));
    canvas.drawCircle(position, node.size * 6, glowPaint);
    
    // Draw node
    final nodePaint = Paint()
      ..color = const Color(0xFF7C4DFF)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(position, node.size, nodePaint);
  }

  @override
  bool shouldRepaint(KeystoneNeuronPainter oldDelegate) => true;
}

class NeuronNode {
  final Offset position;
  final double size;

  NeuronNode({required this.position, required this.size});
}

class NeuronConnection {
  final Offset start;
  final Offset end;
  final double length;
  final double speed;
  final double width;

  NeuronConnection({
    required this.start,
    required this.end,
    required this.length,
    required this.speed,
    required this.width,
  });
}