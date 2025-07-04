import 'package:dali/oone.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart' show timeDilation;
import 'package:vector_math/vector_math_64.dart' as math;
import 'package:dali/l.dart';
import 'package:dali/ooooooone.dart';

class FootballFeatureSelection extends StatefulWidget {
  const FootballFeatureSelection({Key? key}) : super(key: key);

  @override
  _FootballFeatureSelectionState createState() => _FootballFeatureSelectionState();
}

class _FootballFeatureSelectionState extends State<FootballFeatureSelection>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<Color?> _bgAnimation;

  final List<FootballFeature> _features = [
    FootballFeature(
      title: "Tactical Analysis",
      description: "Real-time match insights with AI predictions",
      icon: Icons.analytics,
      color: Colors.blue,
      teamColor: Colors.blue[700]!,
      position: "Manager",
    ),
    FootballFeature(
      title: "Player Stats",
      description: "Detailed performance metrics for every player",
      icon: Icons.people,
      color: Colors.green,
      teamColor: Colors.green[700]!,
      position: "Scoutaa",
    ),
    FootballFeature(
      title: "Training Drills",
      description: "Personalized training programs",
      icon: Icons.directions_run,
      color: Colors.amber,
      teamColor: Colors.amber[700]!,
      position: "Coach",
    ),
    FootballFeature(
      title: "Match Predictor",
      description: "Win probability forecasts",
      icon: Icons.timeline,
      color: Colors.purple,
      teamColor: Colors.purple[700]!,
      position: "Analyst",
    ),
    FootballFeature(
      title: "Injury Prevention",
      description: "Health monitoring and risk assessment",
      icon: Icons.healing,
      color: Colors.red,
      teamColor: Colors.red[700]!,
      position: "Physio",
    ),
    FootballFeature(
      title: "Set Pieces",
      description: "Optimized set piece strategies",
      icon: Icons.sports_soccer,
      color: Colors.teal,
      teamColor: Colors.teal[700]!,
      position: "Specialist",
    ),
  ];

  @override
  void initState() {
    super.initState();
    timeDilation =2; // Slow down animations
    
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
      end: const Color(0xFF1B5E20), // Dark green like pitch
    ).animate(_controller);
    
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    timeDilation = 1.0;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Scaffold(
          backgroundColor: _bgAnimation.value,
          body: Stack(
            children: [
              // Football pitch background
              _buildPitchBackground(),
              
              // Stadium crowd effect
              _buildCrowdEffect(),
              
              // Header
              _buildHeader(),
              
              // Feature grid as player positions
              _buildPlayerFormation(),
              
              // Footer
              _buildFooter(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPitchBackground() {
    return Positioned.fill(
      child: CustomPaint(
        painter: _FootballPitchPainter(
          animationValue: _controller.value,
        ),
      ),
    );
  }

  Widget _buildCrowdEffect() {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      height: 100,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black.withOpacity(0.8),
              Colors.transparent,
            ],
          ),
        ),
        child: Opacity(
          opacity: 0.3,
          child: CustomPaint(
            painter: _CrowdPainter(),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Positioned(
      top: 40,
      left: 0,
      right: 0,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: Column(
            children: [
              Text(
                "MATCH DAY INTELLIGENCE",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1.5,
                  shadows: [
                    Shadow(
                      blurRadius: 10,
                      color: Colors.greenAccent.withOpacity(0.7),
                      offset: const Offset(0, 2),
                      )
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Select your tactical role for today's match",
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

  Widget _buildPlayerFormation() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 150),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;
            
            // 4-3-3 formation positions
            final positions = [
              Offset(width * 0.5, height * 0.8), // GK
              Offset(width * 0.2, height * 0.6), // LB
              Offset(width * 0.4, height * 0.6), // CB1
              Offset(width * 0.6, height * 0.6), // CB2
              Offset(width * 0.8, height * 0.6), // RB
              Offset(width * 0.3, height * 0.45), // CM1
              Offset(width * 0.5, height * 0.45), // CM2
              Offset(width * 0.7, height * 0.45), // CM3
              Offset(width * 0.2, height * 0.3), // LW
              Offset(width * 0.5, height * 0.25), // ST
              Offset(width * 0.8, height * 0.3), // RW
            ];
            
            return Stack(
              children: List.generate(_features.length, (index) {
                return Positioned(
                  left: positions[index].dx - 40,
                  top: positions[index].dy - 40,
                  child: FootballFeatureCard(
                    feature: _features[index],
                    controller: _controller,
                    delay: index * 0.1,
                    position: positions[index],
                  ),
                );
              }),
            );
          },
        ),
      ),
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
              "Tap any position to select your role",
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
                color: Colors.greenAccent,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                              MaterialPageRoute(builder: (context) => MVE()),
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
                "START MATCH ANALYSIS",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FootballFeatureCard extends StatefulWidget {
  final FootballFeature feature;
  final AnimationController controller;
  final double delay;
  final Offset position;

  const FootballFeatureCard({
    Key? key,
    required this.feature,
    required this.controller,
    this.delay = 0.0,
    required this.position,
  }) : super(key: key);

  @override
  _FootballFeatureCardState createState() => _FootballFeatureCardState();
}

class _FootballFeatureCardState extends State<FootballFeatureCard>
    with SingleTickerProviderStateMixin {
  late Animation<double> _cardAnimation;
  late Animation<double> _hoverAnimation;
  late AnimationController _hoverController;
  bool _isHovered = false;
  late AnimationController _ballController;
late Animation<double> _ballAnimation;

  @override
  void initState() {
    super.initState();
    
    
    // Card entrance animation - players running onto the field
    _cardAnimation = CurvedAnimation(
      parent: widget.controller,
      curve: Interval(widget.delay, 1.0, curve: Curves.easeOutBack),
    );
    
    // Hover animation - player jumping
    _hoverController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    
    _hoverAnimation = Tween<double>(begin: 0, end: 2).animate(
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
    _ballController.dispose();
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
        return TacticsBoardPopup(feature: widget.feature);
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
        child: AnimatedBuilder(
          animation: _cardAnimation,
          builder: (context, child) {
            // Player running onto the field animation
            final offsetY = widget.position.dy * (1 - _cardAnimation.value);
            
            return Transform.translate(
              offset: Offset(0, offsetY),
              child: AnimatedBuilder(
                animation: _hoverAnimation,
                builder: (context, child) {
                  // Player jump animation on hover
                  final jumpHeight = -_hoverAnimation.value * 30;
                  
                  return Transform.translate(
                    offset: Offset(0, jumpHeight),
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: widget.feature.teamColor,
                        border: Border.all(
                          color: Colors.white,
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.5),
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              widget.feature.icon,
                              size: 30,
                              color: Colors.white,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.feature.position,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

class TacticsBoardPopup extends StatelessWidget {
  final FootballFeature feature;

  const TacticsBoardPopup({Key? key, required this.feature}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(40),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: const Color(0xFF2E7D32), // Tactics board green
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.7),
              blurRadius: 20,
              spreadRadius: 5,
            ),
          ],
        ),
        child: Stack(
          children: [
            // Tactics board grid
            Positioned.fill(
              child: CustomPaint(
                painter: _TacticsBoardPainter(),
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.all(30),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: feature.teamColor,
                        ),
                        child: Icon(
                          feature.icon,
                          size: 40,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              feature.title,
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 1.2,
                              ),
                            ),
                            Text(
                              feature.description,
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.white.withOpacity(0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 30),
                  
                  // Feature details as match stats
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "MATCH ANALYSIS:",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _TacticalDetail(
                          stat: "Accuracy",
                          value: "92%",
                          color: Colors.green,
                        ),
                        _TacticalDetail(
                          stat: "Impact",
                          value: "High",
                          color: Colors.amber,
                        ),
                        _TacticalDetail(
                          stat: "Time Saved",
                          value: "8.5 hrs/match",
                          color: Colors.blue,
                        ),
                        _TacticalDetail(
                          stat: "Success Rate",
                          value: "87%",
                          color: Colors.green,
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 30),
                  
                  // Action buttons as match controls
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _TacticsButton(
                        text: "BACK",
                        icon: Icons.arrow_back,
                        onPressed: () => Navigator.pop(context),
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 20),
                      _TacticsButton(
                         text: "ACTIVATE",
                        icon: Icons.play_arrow,
                        onPressed: () {},
                        color: Colors.green,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TacticalDetail extends StatelessWidget {
  final String stat;
  final String value;
  final Color color;

  const _TacticalDetail({
    required this.stat,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              stat,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              value,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TacticsButton extends StatelessWidget {
  final String text;
  final IconData icon;
  final VoidCallback onPressed;
  final Color color;

  const _TacticsButton({
    required this.text,
    required this.icon,
    required this.onPressed,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 24),
          const SizedBox(width: 8),
          Text(
            text,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _FootballPitchPainter extends CustomPainter {
  final double animationValue;

  _FootballPitchPainter({required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF1B5E20) // Pitch green
      ..style = PaintingStyle.fill;
    
    // Draw pitch
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
    
    // Pitch markings
    final linePaint = Paint()
      ..color = Colors.white.withOpacity(0.8)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    
    // Center circle
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      60 * animationValue,
      linePaint,
    );
    
    // Center line
    canvas.drawLine(
      Offset(size.width / 2, 0),
      Offset(size.width / 2, size.height),
      linePaint,
    );
    
    // Penalty areas
    final penaltyWidth = size.width * 0.25;
    final penaltyHeight = size.height * 0.3;
    final penaltyTop = (size.height - penaltyHeight) / 2;
    
    // Left penalty area
    canvas.drawRect(
      Rect.fromLTWH(0, penaltyTop, penaltyWidth, penaltyHeight),
      linePaint,
    );
    
    // Right penalty area
    canvas.drawRect(
      Rect.fromLTWH(size.width - penaltyWidth, penaltyTop, penaltyWidth, penaltyHeight),
      linePaint,
    );
    
    // Draw grass texture
    final grassPaint = Paint()
      ..color = const Color(0xFF2E7D32).withOpacity(0.3);
    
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

class _TacticsBoardPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = Colors.white.withOpacity(0.2)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    
    // Draw grid lines
    final gridSize = 30.0;
    for (double x = 0; x < size.width; x += gridSize) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), linePaint);
    }
    for (double y = 0; y < size.height; y += gridSize) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }
    
    // Draw center circle
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      80,
      linePaint,
    );
    
    // Draw penalty areas
    canvas.drawRect(
      Rect.fromLTWH(20, size.height / 2 - 60, 60, 120),
      linePaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(size.width - 80, size.height / 2 - 60, 60, 120),
      linePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _CrowdPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blueGrey[800]!
      ..style = PaintingStyle.fill;
    
    // Draw crowd as rectangles
    final seatWidth = 10.0;
    for (double x = 0; x < size.width; x += seatWidth) {
      final height = 5 + (x % 20);
      canvas.drawRect(
        Rect.fromLTWH(x, size.height - height, seatWidth - 2, height),
        paint..color = Colors.blueGrey!,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class FootballFeature {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final Color teamColor;
  final String position;

  FootballFeature({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.teamColor,
    required this.position,
  });
}