import 'package:flutter/material.dart';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/services.dart';
import 'package:dali/l.dart';

class FootballARApp extends StatelessWidget {
  const FootballARApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Football AR Experience',
      debugShowCheckedModeBanner: false,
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
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  double _scale = 1.0;
  double _previousScale = 1.0;
  Offset _offset = Offset.zero;
  Offset _previousOffset = Offset.zero;
  
  // Animation controllers
  late AnimationController _fieldController;
  late AnimationController _ballController;
  late AnimationController _playerController;
  late AnimationController _pointController;
  late AnimationController _neuronController; // New controller for neurons
  
  // Ball animations
  late Animation<double> _ballRotation;
  late Animation<Offset> _ballPosition;
  
  // Player animations
  final List<Animation<Offset>> _playerPositions = [];
  final List<Animation<double>> _playerRotations = [];
  
  // Tracking point animations
  final List<Animation<Offset>> _pointPositions = [];

  final List<Map<String, dynamic>> _onboardingData = [
    {
      "title": "EXPERIENCE FOOTBALL IN AR",
      "subtitle": "Bring the stadium to your living room ",
      "color": Color(0xFF1A237E),
    },
    {
      "title": "VIRTUAL MATCH ANALYSIS",
      "subtitle": "Analyze player positions and tactics in real-time",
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
    
    // Initialize animation controllers
    _fieldController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..forward();
    
    _ballController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
    
    _playerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
    
    _pointController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();
    
    // New neuron controller
    _neuronController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 30),
    )..repeat();
    _pageController.addListener(() {
    if (_pageController.page?.round() == _currentPage) {
      _startAnimations();
    }
  });
      WidgetsBinding.instance.addPostFrameCallback((_) => _startAnimations());

    // Create ball animations
    _ballRotation = Tween(begin: 0.0, end: 2 * pi).animate(_ballController);
    _ballPosition = TweenSequence<Offset>([
      TweenSequenceItem(tween: Tween(begin: Offset(-100, -50), end: Offset(100, 50)), weight: 3), 
      TweenSequenceItem(tween: Tween(begin: Offset(100, 50), end: Offset(0, -100)), weight: 3), 
      TweenSequenceItem(tween: Tween(begin: Offset(0, -100), end: Offset(-100, -50)), weight: 3), 
    ]).animate(_ballController);
    
    // Create player animations
    for (int i = 0; i < 5; i++) {
      final playerController = AnimationController(
        vsync: this,
        duration: Duration(seconds: 3 + i),
      )..repeat();
      
      _playerPositions.add(TweenSequence<Offset>([
        TweenSequenceItem(tween: Tween(
          begin: Offset(-150 + i * 60, -80 + i * 40), 
          end: Offset(150 - i * 60, 80 - i * 40),
      ), weight: 3  ), 
        TweenSequenceItem(tween: Tween(
          begin: Offset(150 - i * 60, 80 - i * 40), 
          end: Offset(-150 + i * 60, -80 + i * 40),
       ), weight: 3 ), 
      ]).animate(playerController));
      
      _playerRotations.add(Tween(begin: 0.0, end: 2 * pi).animate(playerController));
    }
    
    // Create tracking point animations
    for (int i = 0; i < 10; i++) {
      _pointPositions.add(TweenSequence<Offset>([
        TweenSequenceItem(tween: Tween(
          begin: Offset(-200 + i * 40, -150 + i * 30), 
          end: Offset(200 - i * 40, 150 - i * 30),
        ), weight: 3), 
        TweenSequenceItem(tween: Tween(
          begin: Offset(200 - i * 40, 150 - i * 30), 
          end: Offset(-200 + i * 40, -150 + i * 30),
        ), weight: 3, )
      ]).animate(_pointController));
    }
  }

void _startAnimations() {
  _fieldController.forward();
  _ballController.repeat();
  _playerController.repeat();
  _pointController.repeat();
  _neuronController.repeat();
}
  @override
  void dispose() {
    _pageController.dispose();
    _fieldController.dispose();
    _ballController.dispose();
    _playerController.dispose();
    _pointController.dispose();
    _neuronController.dispose();
    super.dispose();
  }

  void _onScaleStart(ScaleStartDetails details) {
    _previousScale = _scale;
    _previousOffset = details.focalPoint;
  }
void _skipOnboarding() {
  // Stop all animations to prevent memory leaks
  _fieldController.stop();
  _ballController.stop();
  _playerController.stop();
  _pointController.stop();
  _neuronController.stop();
  
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (context) => const LoginScreen()),
  );
}
  void _onScaleUpdate(ScaleUpdateDetails details) {
    setState(() {
      _scale = (_previousScale * details.scale).clamp(0.8, 3.0);
      final newOffset = _offset + (details.focalPoint - _previousOffset);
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

          // Add this inside the Stack children (position it early in the list for proper layering)
Positioned(
  top: MediaQuery.of(context).padding.top + 20,
  right: 20,
  child: TextButton(
    onPressed: _skipOnboarding,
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
          // NEURON BACKGROUND
          AnimatedBuilder(
            animation: _neuronController,
            builder: (context, child) {
              return CustomPaint(
                size: Size.infinite,
                painter: NeuronBackgroundPainter(_neuronController.value),
              );
            },
          ),
          
          // Semi-transparent overlay to make neurons subtle
          Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 0.8,
                colors: [
                  const Color(0xFF1B5E20).withOpacity(0.5),
                  const Color(0xFF0A0E21).withOpacity(0.9),
                ],
                stops: const [0.1, 0.9],
              ),
            ),
          ),
          
          // Interactive AR-like football field
          GestureDetector(
            onScaleStart: _onScaleStart,
            onScaleUpdate: _onScaleUpdate,
            child: Transform(
              transform: Matrix4.identity()
                ..scale(_scale)
                ..translate(_offset.dx, _offset.dy),
              alignment: FractionalOffset.center,
              child: Stack(
                children: [
                  // Football field with animation
                  FadeTransition(
                    opacity: _fieldController,
                    child: CustomPaint(
                      painter: FootballFieldPainter(),
                    ),
                  ),
                  
                  // Players with animations
                  for (int i = 0; i < 5; i++)
                    AnimatedBuilder(
                      animation: _playerPositions[i],
                      builder: (context, child) {
                        return Positioned(
                          left: _playerPositions[i].value.dx,
                          top: _playerPositions[i].value.dy,
                          child: Transform.rotate(
                            angle: _playerRotations[i].value,
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: [Colors.blue, Colors.red, Colors.yellow, Colors.green, Colors.orange][i],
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
                      },
                    ),
                  
                  // Ball with animations
                  AnimatedBuilder(
                    animation: _ballController,
                    builder: (context, child) {
                      return Positioned(
                        left: _ballPosition.value.dx,
                        top: _ballPosition.value.dy,
                        child: Transform.rotate(
                          angle: _ballRotation.value,
                          child: Container(
                            width: 24,
                            height: 24,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [Colors.white, Colors.grey],
                                stops: [0.7, 1.0],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black54,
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
                      );
                    },
                  ),
                  
                  // Tracking points with animations
                  for (int i = 0; i < 10; i++)
                    AnimatedBuilder(
                      animation: _pointController,
                      builder: (context, child) {
                        return Positioned(
                          left: _pointPositions[i].value.dx,
                          top: _pointPositions[i].value.dy,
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
                      },
                    ),
                ],
              ),
            ),
          ),
          
          // Onboarding content
          PageView(
            controller: _pageController,
            onPageChanged: (int page) {
              setState(() {
                _currentPage = page;
                _scale = 1.0;
                _offset = Offset.zero;
                 _fieldController.reset();
  _ballController.reset();
  _playerController.reset();
  _pointController.reset();
  _neuronController.reset();
  _startAnimations();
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
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey.shade800,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 10,
                  ),
                  child: const Text(
                    "START AR EXPERIENCE",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              ),
         
            ),
        Positioned(
          top: MediaQuery.of(context).padding.top + 20,
          right: 20,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.5),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white70, width: 1),
            ),
            child: TextButton(
              onPressed: _skipOnboarding,
              child: const Text(
                "SKIP",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18, // Increased font size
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
              shadows: [Shadow(blurRadius: 10, color: Colors.black)],
            ),
          ),
          const SizedBox(height: 20),
          Container(
            height: 5,
            width: 100,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5),
              color: color,
              boxShadow: [BoxShadow(color: color.withOpacity(0.5), blurRadius: 10)],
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
              shadows: const [Shadow(blurRadius: 10, color: Colors.black)],
            ),
          ),
        ],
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
    
    // Draw field
    final fieldPaint = Paint()..color = const Color(0xFF4CAF50);
    final fieldRect = Rect.fromCenter(center: center, width: fieldWidth, height: fieldHeight);
    canvas.drawRect(fieldRect, fieldPaint);
    
    // Draw lines
    final linePaint = Paint()
      ..color = Colors.yellow
      ..style = PaintingStyle.stroke
      ..strokeWidth = 28.0;
    
    canvas.drawRect(fieldRect, linePaint);
    canvas.drawLine(Offset(center.dx, center.dy - fieldHeight/2), 
                   Offset(center.dx, center.dy + fieldHeight/2), linePaint);
    canvas.drawCircle(center, 30, linePaint);
    
    // Draw penalty areas
    final leftPenalty = Rect.fromCenter(center: Offset(center.dx - 130, center.dy), width: 40, height: 100);
    final rightPenalty = Rect.fromCenter(center: Offset(center.dx + 130, center.dy), width: 40, height: 100);
    canvas.drawRect(leftPenalty, linePaint);
    canvas.drawRect(rightPenalty, linePaint);
    
    // Draw goals
    canvas.drawRect(Rect.fromCenter(center: Offset(center.dx - 155, center.dy), width: 10, height: 60), linePaint);
    canvas.drawRect(Rect.fromCenter(center: Offset(center.dx + 155, center.dy), width: 10, height: 60), linePaint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

class NeuronBackgroundPainter extends CustomPainter {
  final double animationValue;
  final Random random = Random(42);
  final List<NeuronNode> nodes = [];
  final List<NeuronConnection> connections = [];

  NeuronBackgroundPainter(this.animationValue) {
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
    for (final node in nodes) {
      // Find closest nodes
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
            speed: 8.6+ random.nextDouble() * 4,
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
    // Draw dark background
    final backgroundPaint = Paint()..color = const Color(0xFF050818);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), backgroundPaint);
    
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
      ..color = Colors.amberAccent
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
  bool shouldRepaint(NeuronBackgroundPainter oldDelegate) => true;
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