import 'package:dali/stat/scarppinnnng2/screens/categoryScreem%20copy.dart';
import 'package:flutter/material.dart';
import 'package:dali/design_course/football_match_app_theme.dart.dart';
import 'package:dali/design_course/course_info_screen.dart';
import 'package:dali/design_course/v2.dart';

class FootballMatchHomeScreen extends StatefulWidget {
  @override
  _FootballMatchHomeScreenState createState() => _FootballMatchHomeScreenState();
}

class _FootballMatchHomeScreenState extends State<FootballMatchHomeScreen>  
   with TickerProviderStateMixin { // ✅ Suppor
  late AnimationController _controller;
  late Animation<double> _headerAnimation;
  late Animation<double> _searchBarAnimation;
  late Animation<double> _categoryAnimation;
  late Animation<double> _matchesAnimation;
  late Animation<Color?> _bgAnimation;
  late AnimationController _ballController;
late Animation<double> _bounceAnimation;
late Animation<double> _spinAnimation;
  late Animation<double> _featureAnimation;

  MatchType selectedMatchType = MatchType.upcoming;

  @override
  void initState() {
    super.initState();

     _ballController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2000),
  )..repeat(reverse: true);
  
    
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    _bounceAnimation = Tween<double>(begin: 0, end: -30).animate(
    CurvedAnimation(
      parent: _ballController,
      curve: Curves.easeInOut,
    ),
  );
  
  // Spinning effect (rotates the ball)
  _spinAnimation = Tween<double>(begin: 0, end: 2).animate(
    CurvedAnimation(
      parent: _ballController,
      curve: Curves.linear,
    ),
  );


    _bgAnimation = ColorTween(
      begin: Color(0xFF0A1E12),
      end: Color(0xFF0A1E12),
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutQuad,
    ));

    _headerAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval(0.0, 0.3, curve: Curves.easeOutBack),
      ));

    _searchBarAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval(0.2, 0.5, curve: Curves.easeOutQuad),
      ));

    _categoryAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval(0.3, 0.6, curve: Curves.easeOutQuad),
    ));

    _matchesAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval(0.5, 0.8, curve: Curves.easeOutQuad),
      ));

    _featureAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval(0.7, 1.0, curve: Curves.easeOutBack),
      ));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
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
              // Animated pitch background
              Positioned.fill(
                child: CustomPaint(
                  painter: _PitchLinesPainter(
                    animationValue: _controller.value,
                  ),
                ),
              ),
              
              // Gradient overlay
              Positioned.fill(
                child: IgnorePointer(
                  child: Opacity(
                    opacity: 0.3,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          center: Alignment.topCenter,
                          radius: 1.5,
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.7),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Team color stripes at bottom
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: 120,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        // Color(0xFF0055A4).withOpacity(0.6),
                        // Color(0xFFDA291C).withOpacity(0.6),
                      ],
                      stops: [0.3, 0.7],
                    ),
                  ),
                ),
              ),

              SingleChildScrollView(
                physics: BouncingScrollPhysics(),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      SizedBox(height: MediaQuery.of(context).padding.top + 20),
                      
                      // Header with animations
                      ScaleTransition(
                        scale: _headerAnimation,
                        child: FadeTransition(
                          opacity: _headerAnimation,
                          child: _buildAppBar(),
                        ),
                      ),
                      
                      SizedBox(height: 30),
                      
                      // Search bar with animations
                      SlideTransition(
                        position: Tween<Offset>(
                          begin: Offset(0, 0.3),
                          end: Offset.zero,
                        ).animate(CurvedAnimation(
                          parent: _controller,
                          curve: Interval(0.2, 0.5, curve: Curves.easeOutQuad),
                        )),
                        child: FadeTransition(
                          opacity: _searchBarAnimation,
                          child: _buildSearchBar(),
                        ),
                      ),
                      
                      SizedBox(height: 30),
                      
                      // Match type selector
                      SlideTransition(
                        position: Tween<Offset>(
                          begin: Offset(0, 0.3),
                          end: Offset.zero,
                        ).animate(CurvedAnimation(
                          parent: _controller,
                          curve: Interval(0.3, 0.6, curve: Curves.easeOutQuad),
                        )),
                        child: FadeTransition(
                          opacity: _categoryAnimation,
                          child: _buildMatchTypeSelector(),
                        ),
                      ),
                      
                      SizedBox(height: 30),
                      
                      // Featured matches
                      SlideTransition(
                        position: Tween<Offset>(
                          begin: Offset(0, 0.3),
                          end: Offset.zero,
                        ).animate(CurvedAnimation(
                          parent: _controller,
                          curve: Interval(0.5, 0.8, curve: Curves.easeOutQuad),
                        )),
                        child: FadeTransition(
                          opacity: _matchesAnimation,
                          child: _buildFeaturedMatches(),
                        ),
                      ),
                      
                      SizedBox(height: 30),
                      
                      // Features grid
                      ScaleTransition(
                        scale: _featureAnimation,
                        child: FadeTransition(
                          opacity: _featureAnimation,
                          child: _buildFeatureGateways(),
                        ),
                      ),
                      
                      SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAppBar() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Football Match',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 22,
                  fontWeight: FontWeight.w300,
                  letterSpacing: 1.2,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Analytics Dashboard',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(
                      blurRadius: 10,
                      color: Colors.black.withOpacity(0.3),
                      offset: Offset(0, 2),
                       ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [
                Colors.white.withOpacity(0.3),
                Colors.white.withOpacity(0.1),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 10,
                offset: Offset(0, 4), ),
            ],
          ),
          child: 
          ElevatedButton(
onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => FootballFeatureSelection()),
            );
          },            child: 
          OverflowBox(
             maxWidth: double.infinity,
    maxHeight: double.infinity,
            child: AnimatedBuilder(
                animation: _ballController,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(0, _bounceAnimation.value),
                    child: Transform.rotate(
                      angle: _spinAnimation.value * 3.14, // 3.14 radians = 180 degrees
              //         child: Icon(
              // Icons.sports_football_rounded,
              // size: 60,
              // color: Colors.white,
              //         ),
              child:
              
              Container(
                height: 100,
                width: 100,
                child: Image.asset("assets/images/ball2.png",fit: BoxFit.fill,))
                    ),
                  );
                },
              ),
          ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      height: 58,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(width: 20),
          Icon(Icons.search, 
              color: FootballMatchAppTheme.darkGrey.withOpacity(0.7)),
          SizedBox(width: 16),
          Expanded(
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search matches, teams...',
                border: InputBorder.none,
                hintStyle: TextStyle(
                  color: FootballMatchAppTheme.grey,
                  fontSize: 16,
                ),
              ),
              style: TextStyle(
                color: FootballMatchAppTheme.darkerText,
                fontWeight: FontWeight.w500,
                fontSize: 16,
              ),
            ),
          ),
          SizedBox(width: 20),
        ],
      ),
    );
  }

  Widget _buildMatchTypeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 8, bottom: 8),
          child: Text(
            'MATCH TYPE',
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.5,
            ),
          ),
        ),
        Container(
          height: 52,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              _buildMatchTypeButton('Upcoming', MatchType.upcoming),
              _buildMatchTypeButton('Live', MatchType.live),
              _buildMatchTypeButton('Completed', MatchType.completed),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMatchTypeButton(String text, MatchType type) {
    bool isSelected = selectedMatchType == type;
    return Expanded(
      child: Padding(
        padding: EdgeInsets.all(4),
        child: AnimatedContainer(
          duration: Duration(milliseconds: 300),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            gradient: isSelected
                ? LinearGradient(
                    colors: [
                      FootballMatchAppTheme.pitchGreen,
                      Color(0xFF4CAF50),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            color: isSelected ? null : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () {
                setState(() {
                  selectedMatchType = type;
                });
              },
              child: Center(
                child: Text(
                  text,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.white.withOpacity(0.8),
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeaturedMatches() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 8, bottom: 12),
          child: Text(
            'FEATURED MATCHES',
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.5,
            ),
          ),
        ),
        _buildMatchCard(
          homeTeam: 'FC Barcelona',
          awayTeam: 'Real Madrid',
          league: 'La Liga',
          date: 'Today, 20:45',
          isLive: true,
          homeScore: 2,
          awayScore: 1,
        ),
        SizedBox(height: 16),
        _buildMatchCard(
          homeTeam: 'Liverpool',
          awayTeam: 'Manchester City',
          league: 'Premier League',
          date: 'Tomorrow, 18:30',
          isLive: false,
        ),
        SizedBox(height: 16),
        _buildMatchCard(
          homeTeam: 'Bayern Munich',
          awayTeam: 'Dortmund',
          league: 'Bundesliga',
          date: 'Yesterday',
          isLive: false,
          isCompleted: true,
          homeScore: 3,
          awayScore: 2,
        ),
      ],
    );
  }

  Widget _buildMatchCard({
    required String homeTeam,
    required String awayTeam,
    required String league,
    required String date,
    bool isLive = false,
    bool isCompleted = false,
    int? homeScore,
    int? awayScore,
  }) {
    return Container(
      padding: EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 15,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                league,
                style: TextStyle(
                  color: FootballMatchAppTheme.darkGrey,
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: isLive 
                      ? Colors.red.withOpacity(0.15)
                      : isCompleted
                          ? Colors.grey.withOpacity(0.15)
                          : FootballMatchAppTheme.nearlyBlue.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: 
                Text(
                  isLive ? 'LIVE' : isCompleted ? 'COMPLETED' : 'UPCOMING',
                  style: TextStyle(
                    color: isLive 
                        ? Colors.red
                        : isCompleted
                            ? Colors.grey[700]
                            : FootballMatchAppTheme.nearlyBlue,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                children: [
                  _buildTeamLogo(homeTeam),
                  SizedBox(height: 10),
                  Text(
                    homeTeam,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: FootballMatchAppTheme.darkerText,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              
              if (isLive || isCompleted) ...[
                Column(
                  children: [
                    Text(
                      '$homeScore - $awayScore',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: FootballMatchAppTheme.darkerText,
                      ),
                    ),
                    if (isLive)
                      Padding(
                        padding: EdgeInsets.only(top: 6),
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '65\'',
                            style: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ] else ...[
                Column(
                  children: [
                    Text(
                      'VS',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: FootballMatchAppTheme.darkGrey,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      date,
                      style: TextStyle(
                        color: FootballMatchAppTheme.grey,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ],
              
              Column(
                children: [
                  _buildTeamLogo(awayTeam),
                  SizedBox(height: 10),
                  Text(
                    awayTeam,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: FootballMatchAppTheme.darkerText,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 20),
          Divider(height: 1, color: Colors.grey[300]),
          SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildActionButton('STATS', Icons.analytics),
              _buildActionButton('LINEUPS', Icons.people),
              _buildActionButton('H2H', Icons.compare),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTeamLogo(String team) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.grey[200],
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
        image: DecorationImage(
          image: AssetImage('assets/images/${team.toLowerCase().replaceAll(' ', '_')}.png'),
          fit: BoxFit.contain,
        ),
      ),
    );
  }

  Widget _buildActionButton(String text, IconData icon) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () {
Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => CategoriesScreen()),
            );        },
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: FootballMatchAppTheme.nearlyBlue,
                size: 20,
              ),
              SizedBox(width: 6),
              Text(
                text,
                style: TextStyle(
                  color: FootballMatchAppTheme.nearlyBlue,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

 Widget _buildFeatureGateways() {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: EdgeInsets.only(left: 8, bottom: 16),
        child: Text(
          'APP FEATURES',
          style: TextStyle(
            color: Colors.white.withOpacity(0.8),
            fontSize: 14,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
          ),
        ),
      ),
      GridView.count(
        shrinkWrap: true,
        physics: NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.1,
        children: [
          _buildFeatureCard(
            icon: Icons.analytics,
            title: "Match Stats",
            gradient: LinearGradient(
              colors: [Color(0xFF00C6FF), Color(0xFF0072FF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            onTap: () => _navigateToStats(context),
          ),
          _buildFeatureCard(
            icon: Icons.people,
            title: "Team Lineups",
            gradient: LinearGradient(
              colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            onTap: () => _navigateToLineups(context),
          ),
          _buildFeatureCard(
            icon: Icons.emoji_events,
            title: "Tournaments",
            gradient: LinearGradient(
              colors: [Color(0xFFFFC107), Color(0xFFFF9800)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            onTap: () => _navigateToTournaments(context),
          ),
          _buildFeatureCard(
            icon: Icons.compare_arrows,
            title: "Head to Head",
            gradient: LinearGradient(
              colors: [Color(0xFF9C27B0), Color(0xFF673AB7)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            onTap: () => _navigateToH2H(context),
          ),
        ],
      ),
    ],
  );
}

// Add these methods inside your _FootballMatchHomeScreenState class

void _navigateToStats(BuildContext context) {
  Navigator.push(
    context,
    // MaterialPageRoute(
    //   builder: (context) => FootballMatchDetailScreen(
    //     homeTeam: 'Barcelona',
    //     awayTeam: 'Real Madrid',
    //   ),
    // ),
                                  MaterialPageRoute(builder: (context) => CategoriesScreen()),

  );
}

void _navigateToLineups(BuildContext context) {
  Navigator.push(
    context,
    // MaterialPageRoute(
    //   builder: (context) => FootballMatchDetailScreen(
    //     homeTeam: 'Liverpool',
    //     awayTeam: 'Man City',
    //   ),
    // ),
                                  MaterialPageRoute(builder: (context) => CategoriesScreen()),

  );
}

void _navigateToTournaments(BuildContext context) {
  Navigator.push(
    context,
    // MaterialPageRoute(
    //   builder: (context) => FootballMatchDetailScreen(
    //     homeTeam: 'Bayern',
    //     awayTeam: 'Dortmund',
    //   ),
    // ),
                                  MaterialPageRoute(builder: (context) => CategoriesScreen()),

  );
}

void _navigateToH2H(BuildContext context) {
  Navigator.push(
    context,
    // MaterialPageRoute(
    //   builder: (context) => FootballMatchDetailScreen(
    //     homeTeam: 'PSG',
    //     awayTeam: 'Marseille',
    //   ),
    // ),
                                  MaterialPageRoute(builder: (context) => CategoriesScreen()),

  );
}

// Then update your _buildFeatureCard calls to use these methods:
Widget _buildFeatureCard({
  required IconData icon,
  required String title,
  required Gradient gradient,
  required VoidCallback onTap,
}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Background with gradient and pattern
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: gradient,
            ),
            child: Opacity(
              opacity: 0.1,
              child: CustomPaint(
                painter: _FootballPatternPainter(),
              ),
            ),
          ),
          
          // Content
          Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          "Explore",
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 12,
                          ),
                        ),
                        SizedBox(width: 4),
                        Icon(
                          Icons.arrow_forward,
                          color: Colors.white,
                          size: 16,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Shine effect
          Positioned(
            top: -20,
            left: -20,
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.1),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
  Widget _buildFeatureGateway({
    required IconData icon,
    required String title,
    required Color color,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          // Add navigation here
        },
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.95),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 12,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      color.withOpacity(0.2),
                      color.withOpacity(0.1),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 36,
                  color: color,
                ),
              ),
              SizedBox(height: 12),
              Text(
                title,
                style: TextStyle(
                  color: FootballMatchAppTheme.darkerText,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              SizedBox(height: 6),
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: FootballMatchAppTheme.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum MatchType {
  upcoming,
  live,
  completed,
}

class _PitchLinesPainter extends CustomPainter {
  final double animationValue;

  _PitchLinesPainter({required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.08 * animationValue)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    // Draw center circle
    canvas.drawCircle(
      Offset(size.width/2, size.height/2),
      80 * animationValue,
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
      5,
      paint..style = PaintingStyle.fill,
    );

    // Draw penalty arcs
    Path path = Path();
    path.arcTo(
      Rect.fromCircle(
        center: Offset(size.width/2, 80),
        radius: 60
      ),
      -3.14/2,
      3.14,
      false,
    );
    canvas.drawPath(path, paint);

    path = Path();
    path.arcTo(
      Rect.fromCircle(
        center: Offset(size.width/2, size.height - 80),
        radius: 60
      ),
      3.14/2,
      3.14,
      false,
    );
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _FootballPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    // Draw hexagon pattern
    final double hexSize = 20.0;
    final double hexWidth = hexSize * 2;
    final double hexHeight = hexSize * 1.732; // sqrt(3)

    for (double y = -hexHeight; y < size.height + hexHeight; y += hexHeight * 1.5) {
      for (double x = -hexWidth; x < size.width + hexWidth; x += hexWidth * 0.75) {
        final path = Path()
          ..moveTo(x + hexSize * 0.5, y)
          ..lineTo(x + hexSize * 1.5, y)
          ..lineTo(x + hexSize * 2.0, y + hexHeight * 0.5)
          ..lineTo(x + hexSize * 1.5, y + hexHeight)
          ..lineTo(x + hexSize * 0.5, y + hexHeight)
          ..lineTo(x, y + hexHeight * 0.5)
          ..close();
        
        canvas.drawPath(path, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}