import 'package:flutter/material.dart';
import 'package:dali/one.dart';
import 'package:dali/oone.dart';
import 'package:dali/stat/scarppinnnng2/screens/categoryScreem copy.dart';

import 'package:dali/design_course/football_match_app_theme.dart.dart';

class FootballMatchDetailScreen extends StatefulWidget {
  final String homeTeam;
  final String awayTeam;
  final String score;
  final bool isLive;

  const FootballMatchDetailScreen({
    Key? key,
    required this.homeTeam,
    required this.awayTeam,
    this.score = "2 - 1",
    this.isLive = false,
  }) : super(key: key);

  @override
  _FootballMatchDetailScreenState createState() => _FootballMatchDetailScreenState();
}

class _FootballMatchDetailScreenState extends State<FootballMatchDetailScreen>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacityAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1000),
    );

    _opacityAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval(0.0, 0.5, curve: Curves.easeIn),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.95, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval(0.3, 1.0, curve: Curves.easeOutBack),
      ),
    );

    _slideAnimation = Tween<Offset>(
      begin: Offset(0, 0.2),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutQuart,
      ),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FootballMatchAppTheme.pitchGreen,
      body: Stack(
        children: [
          // Animated background
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Opacity(
                  opacity: _opacityAnimation.value,
                  child: Transform.scale(
                    scale: 1.0 + (0.05 * (1 - _opacityAnimation.value)),
                    child: CustomPaint(
                      painter: _PitchLinesPainter(),
                    ),
                  ),
                );
              },
            ),
          ),

          // Content
          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Header with back button
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        IconButton(
                          icon: Icon(Icons.arrow_back_ios, color: Colors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                        Spacer(),
                        if (widget.isLive)
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.circle, color: Colors.white, size: 12),
                                SizedBox(width: 6),
                                Text(
                                  'LIVE',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),

                  // Teams and score
                  FadeTransition(
                    opacity: _opacityAnimation,
                    child: ScaleTransition(
                      scale: _scaleAnimation,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24.0),
                        child: Column(
                          children: [
                            _buildTeamWidget(widget.homeTeam, true),
                            SizedBox(height: 16),
                            Text(
                              widget.score,
                              style: TextStyle(
                                fontSize: 42,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 16),
                            _buildTeamWidget(widget.awayTeam, false),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Stats cards
                  SlideTransition(
                    position: _slideAnimation,
                    child: FadeTransition(
                      opacity: _opacityAnimation,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Card(
                          elevation: 8,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              children: [
                                _buildStatRow('Shots', '24', '12'),
                                SizedBox(height: 12),
                                _buildStatRow('Possession', '65%', '35%'),
                                SizedBox(height: 12),
                                _buildStatRow('Corners', '8', '3'),
                                SizedBox(height: 12),
                                _buildStatRow('Fouls', '14', '18'),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Analysis button
                  SlideTransition(
                    position: _slideAnimation,
                    child: FadeTransition(
                      opacity: _opacityAnimation,
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: FootballMatchAppTheme.nearlyBlue,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            
                          ),
                          padding: EdgeInsets.symmetric(
                              vertical: 16,
                              horizontal: 32),
                                                      elevation: 8,

                          // onPressed: () {
                           
                          // },
                          ),

                          onPressed: () { 
                             Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => CategoriesScreen()),
                              // MaterialPageRoute(builder: (context) => MVE()),
                            );
                           },
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Start Analysis',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(width: 8),
                              Icon(Icons.arrow_forward),
                            ],
                          ),
                        // ), onPressed: () {  }, child: null,
                      ),
                    ),
                  )  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTeamWidget(String team, bool isHome) {
      final teamInitial = team.isEmpty ? '' : team.substring(0, 1);

    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Center(
            child: Text(
                          teamInitial, // Use the safe initial here

              // team.substring(0, 1),
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: FootballMatchAppTheme.pitchGreen,
              ),
            ),
          ),
        ),
        SizedBox(height: 8),
        Text(
          team,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildStatRow(String label, String homeValue, String awayValue) {
    return Row(
      children: [
        Expanded(
          child: Text(
            homeValue,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
        Expanded(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 14,
            ),
          ),
        ),
        Expanded(
          child: Text(
            awayValue,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
      ],
    );
  }
}

class _PitchLinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.1)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // Draw center circle
    canvas.drawCircle(
      Offset(size.width/2, size.height/2),
      60,
      paint,
    );

    // Draw halfway line
    canvas.drawLine(
      Offset(size.width/2, 0),
      Offset(size.width/2, size.height),
      paint,
    );

    // Draw center spot
    canvas.drawCircle(
      Offset(size.width/2, size.height/2),
      4,
      paint..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}