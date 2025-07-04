// screens/standings_screen.dart
import 'package:flutter/material.dart';
import 'package:dali/stat/scarppinnnng2/models/Stage.dart';
import 'package:dali/stat/scarppinnnng2/screens/PreviousPRound.dart';
import 'package:dali/stat/scarppinnnng2/screens/PreviousRoundsScreen.dart';
import 'package:dali/stat/scarppinnnng2/screens/TeamDetailScreen.dart';

import 'package:dali/stat/scarppinnnng2/screens/TeamStatisticsScreen.dart';
import 'package:dali/stat/scarppinnnng2/screens/TeamOfWeekScreen.dart';

import 'package:dali/stat/scarppinnnng2/services/    api_service.dart';
import 'package:cached_network_image/cached_network_image.dart';
class BouncingBallButton extends StatefulWidget {
  final String tournamentId;
  final String seasonId;

  const BouncingBallButton({
    Key? key,
    required this.tournamentId,
    required this.seasonId,
  }) : super(key: key);

  @override
  _BouncingBallButtonState createState() => _BouncingBallButtonState();
}

class _BouncingBallButtonState extends State<BouncingBallButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;
  late Animation<double> _verticalMovement;
  late Animation<double> _shadow;

  @override
  void initState() {
    super.initState();
    
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    )..repeat(reverse: true);

    _scale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.85), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 0.85, end: 1.1), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.1, end: 1.0), weight: 30),
    ]).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _verticalMovement = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -20.0), weight: 30),
      TweenSequenceItem(tween: Tween(begin: -20.0, end: 0.0), weight: 70),
    ]).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _shadow = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 8.0, end: 4.0), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 4.0, end: 8.0), weight: 70),
    ]).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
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
        return Transform.translate(
          offset: Offset(0, _verticalMovement.value),
          child: Transform.scale(
            scale: _scale.value,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Colors.deepOrange, Colors.amberAccent],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: _shadow.value,
                    spreadRadius: _shadow.value / 2,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              child: GestureDetector(  // Replaced InkWell with GestureDetector
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => TeamOfWeekScreen(
                        tournamentId: widget.tournamentId,
                        seasonId: widget.seasonId,
                      ),
                    ),
                  );
                },
                child: const Padding(
                  padding: EdgeInsets.all(16),
                  child: Icon(
                    Icons.sports_soccer,
                    size: 30,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class StandingsScreen extends StatefulWidget {
  final String tournamentId;
  final String seasonId;

  const StandingsScreen({
    Key? key,
    required this.tournamentId,
    required this.seasonId,
  }) : super(key: key);

  @override
  State<StandingsScreen> createState() => _StandingsScreenState();
}

class _StandingsScreenState extends State<StandingsScreen> {
  late Future<List<Standing>> _standingsFuture;

  @override
  void initState() {
    super.initState();
    _standingsFuture = ApiService().fetchStandings(
      widget.tournamentId, 
      widget.seasonId
    );
  }
  
  void _refreshData() {
    setState(() {
      _standingsFuture = ApiService().fetchStandings(
        widget.tournamentId, 
        widget.seasonId
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Modern gradient app bar with curved bottom
          SliverAppBar(
          
            expandedHeight: 130,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              
              title: const Text('League Standings',style: TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.bold,
      color: Colors.black87, // Dark text on yellow background
      letterSpacing: 1.5,
      shadows: [
        Shadow(
          offset: Offset(0, 1),
          blurRadius: 2,
          color: Colors.black26,
        ),
      ],
    ),),
            
              centerTitle: true,
              titlePadding: const EdgeInsets.only(bottom: 43),
              background: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.yellow.shade800, Colors.yellow.shade600],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
            ),
            shape: const ContinuousRectangleBorder(
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(40),
                bottomRight: Radius.circular(40),
              ),
            ),
          ),

          // In StandingsScreen build method (after the SliverAppBar)
SliverToBoxAdapter(
  child: Padding(
    padding: const EdgeInsets.all(16.0),
    child: 
//     TweenAnimationBuilder(
//   duration: const Duration(milliseconds: 800),
//   tween: Tween<double>(begin: 1.0, end: 0.95),
//   curve: Curves.easeInOut,
//   builder: (context, scale, child) {
//     return Transform.scale(
//       scale: scale,
//       child: Container(
//         decoration: BoxDecoration(
//           shape: BoxShape.circle,
//           gradient: LinearGradient(
//             colors: [Colors.deepOrange, Colors.amberAccent],
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//           ),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.3),
//               blurRadius: 8,
//               spreadRadius: 2,
//             )
//           ],
//         ),
//         child: Material(
//           color: Colors.transparent,
//           child: InkWell(
//             borderRadius: BorderRadius.circular(50),
//             onTap: () {
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder: (context) => TeamOfWeekScreen(
//                     tournamentId: widget.tournamentId,
//                     seasonId: widget.seasonId,
//                   ),
//                 ),
//               );
//             },
//             child: Padding(
//               padding: const EdgeInsets.all(16),
//               child: Icon(
//                 Icons.sports_soccer, // Football-specific icon
//                 size: 30,
//                 color: Colors.white,
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   },
// )



BouncingBallButton(
  tournamentId: widget.tournamentId,
  seasonId: widget.seasonId,
)
//     ElevatedButton(
//       style: ElevatedButton.styleFrom(
//         backgroundColor: Colors.yellow.shade700,
//         padding: const EdgeInsets.symmetric(vertical: 16),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(12),
//         ),
//       ),
//       onPressed: () {
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (context) => TeamOfWeekScreen(
//               tournamentId: widget.tournamentId,
//               seasonId: widget.seasonId,
//             ),
//           ),
//         );
//       },
//       child: ShaderMask(
//   shaderCallback: (bounds) => LinearGradient(
//     colors: [Colors.deepOrange, Colors.amberAccent],
//     begin: Alignment.topLeft,
//     end: Alignment.bottomRight,
//   ).createShader(Rect.fromLTWH(0, 0, bounds.width, bounds.height)),
//   child: const Text(
//     'View Previous Rounds',
//     style: TextStyle(
//       fontSize: 20,
//       fontWeight: FontWeight.bold,
//       color: Colors.black87, // Dark text on yellow background
//       letterSpacing: 1.5,
//       shadows: [
//         Shadow(
//           offset: Offset(0, 1),
//           blurRadius: 2,
//           color: Colors.black26,
//         ),
//       ],
//     ),
//   ),
// ),


//     ),
  ),
),


         // In StandingsScreen build method (after the SliverAppBar)
SliverToBoxAdapter(
  child: Padding(
    padding: const EdgeInsets.all(16.0),
    child: 
//      TweenAnimationBuilder(
//   duration: const Duration(milliseconds: 800),
//   tween: Tween<double>(begin: 1.0, end: 0.95),
//   curve: Curves.easeInOut,
//   builder: (context, scale, child) {
//     return Transform.scale(
//       scale: scale,
//       child: Container(
//         decoration: BoxDecoration(
//           shape: BoxShape.circle,
//           gradient: LinearGradient(
//             colors: [Colors.deepOrange, Colors.amberAccent],
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//           ),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.3),
//               blurRadius: 8,
//               spreadRadius: 2,
//             )
//           ],
//         ),
//         child: Material(
//           color: Colors.transparent,
//           child: InkWell(
//             borderRadius: BorderRadius.circular(50),
//             onTap: () {
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder: (context) => FixturesScreen(
//                     tournamentId: widget.tournamentId,
//                     seasonId: widget.seasonId,
//                   ),
//                 ),
//               );
//             },
//             child: Padding(
//               padding: const EdgeInsets.all(16),
//               child: Icon(
//                 Icons.sports_soccer, // Football-specific icon
//                 size: 30,
//                 color: Colors.white,
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   },
// )
BouncingBallButton(
  tournamentId: widget.tournamentId,
  seasonId: widget.seasonId,
)
    
  ),
),   
          // Content area
          FutureBuilder<List<Standing>>(
            future: _standingsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.yellow),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Loading Standings',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              } else if (snapshot.hasError) {
                return SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, size: 48, color: Colors.red),
                        const SizedBox(height: 16),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Text(
                            'Failed to load standings:\n${snapshot.error}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.yellow.shade600,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 12),
                          ),
                          onPressed: _refreshData,
                          child: const Text(
                            'Try Again',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.table_chart, size: 48, color: Colors.grey.shade400),
                        const SizedBox(height: 16),
                        const Text(
                          'No standings available',
                          style: TextStyle(fontSize: 18),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final standings = snapshot.data!;
              return SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _buildHeaderRow(),
                    ...standings.map((standing) => 
                      _buildTeamRow(context, standing,'')
                    ).toList(),
                  ]),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderRow() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.yellow.shade50,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(12),
          topRight: Radius.circular(12),
        ),
      ),
      child: Row(
        children: [
          const SizedBox(width: 36, child: Text('#', style: _headerStyle)),
          const SizedBox(width: 8),
          const Expanded(flex: 4, child: Text('Team', style: _headerStyle)),
          const SizedBox(width: 8),
          _headerCell('P'),
          _headerCell('W'),
          _headerCell('D'),
          _headerCell('L'),
          _headerCell('GF'),
          _headerCell('GA'),
          _headerCell('GD'),
          _headerCell('Pts', flex: 2),
        ],
      ),
    );
  }

  Widget _headerCell(String text, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        style: _headerStyle,
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildTeamRow(BuildContext context, Standing standing, dynamic standings,) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      child: InkWell(
        onTap: () {


          // Add this custom football animation when navigating
Navigator.push(
  context,
  PageRouteBuilder(
    transitionDuration: const Duration(milliseconds: 300),
    reverseTransitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (_, animation, secondaryAnimation) => TeamDetailsScreen(
    teamId: standing.team.id,
                // teamName: standing.team.name, 
                
                
                 tournamentId: widget.tournamentId, sesonId: widget.seasonId,teamName: standing.team.name,
          //       // sesonId: widget.seasonId, tourId: widget.tournamentId
    ),
    // transitionsBuilder: (_, animation, secondaryAnimation, child) {
    //   // Football animation curve (bounce effect)
    //   final curve = Curves.elasticOut;
    //   final curvedAnimation = CurvedAnimation(
    //     parent: animation,
    //     curve: curve,
    //   );

    //   // Football initial position (bottom center)
    //   final offsetTween = Tween<Offset>(
    //     begin: const Offset(0, 1.2), // Start below screen
    //     end: Offset.zero,
    //   );

    //   // Football scaling effect
    //   final scaleTween = Tween<double>(
    //     begin: 0.2,
    //     end: 1.0,
    //   );

    //   // Football rotation effect
    //   final rotationTween = Tween<double>(
    //     begin: -0.5,
    //     end: 0.0,
    //   );

    //   return Stack(
    //     children: [
    //       // Background fade effect
    //       FadeTransition(
    //         opacity: Tween<double>(begin: 0.0, end: 1.0).animate(curvedAnimation),
    //         child: child,
    //       ),
          
    //       // Football trajectory animation
    //       PositionedTransition(
    //         rect: RelativeRectTween(
    //           begin: RelativeRect.fromLTRB(
    //             MediaQuery.of(context).size.width / 2 - 30,
    //             MediaQuery.of(context).size.height,
    //             MediaQuery.of(context).size.width / 2 - 30,
    //             0,
    //           ),
    //           end: RelativeRect.fill,
    //         ).animate(curvedAnimation),
    //         child: ScaleTransition(
    //           scale: scaleTween.animate(curvedAnimation),
    //           child: RotationTransition(
    //             turns: rotationTween.animate(curvedAnimation),
    //             child: AnimatedOpacity(
    //               opacity: (animation.value < 0.8) ? 1.0 : 0.0,
    //               duration: const Duration(milliseconds: 200),
    //               child: const Icon(
    //                 Icons.sports_soccer,
    //                 size: 60,
    //                 color: Colors.white,
    //               ),
    //             ),
    //           ),
    //         ),
    //       ),
          
    //       // Main content scaling up
    //       ScaleTransition(
    //         scale: scaleTween.animate(curvedAnimation),
    //         child: SlideTransition(
    //           position: offsetTween.animate(curvedAnimation),
    //           child: child,
    //         ),
    //       ),
    //     ],
    //   );
    //},
  ),
);
          // Navigator.push(
          //   context,
          //   MaterialPageRoute(
          //     builder: (context) => TeamDetailsScreen(
          //       teamId: standing.team.id,
          //       teamName: standing.team.name, 
                
          //       tournamentId: widget.tournamentId, seasonId: widget.seasonId
          //       // sesonId: widget.seasonId, tourId: widget.tournamentId
          //     ),
          //   ),
          //   );


            // MaterialPageRoute(
            //   builder: (context) => TeamStatisticsScreen(
            //     teamId: standing.team.id,
            //     tournamentId: widget.tournamentId,
            //     seasonId: widget.seasonId,
            //     // teamName: standing.team.name,
            //     // sesonId: widget.seasonId, tourId: widget.tournamentId
            //   ),
            // ),
          
        },
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: standing.position <= 4 
              ? Border.all(color: Colors.green.shade200, width: 1.5)
              : standing.position >= standings.length - 3 
                ? Border.all(color: Colors.red.shade200, width: 1.5)
                : null,
          ),
          child: Row(
            children: [
              // Position with colored background for top teams
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: standing.position == 1 
                    ? Colors.amber.shade100
                    : standing.position <= 4
                      ? Colors.green.shade100
                      : standing.position >= standings.length - 3
                        ? Colors.red.shade100
                        : Colors.blue.shade50,
                ),
                alignment: Alignment.center,
                child: Text(
                  '${standing.position}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: standing.position == 1 
                      ? Colors.amber.shade800
                      : standing.position <= 4
                        ? Colors.green.shade800
                        : standing.position >= standings.length - 3
                          ? Colors.red.shade800
                          : Colors.yellow.shade800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Team logo and name
              Expanded(
                flex: 4,
                child: Row(
                  children: [
                    if (standing.team.logo != null)
                      CachedNetworkImage(
                        imageUrl: standing.team.logo!,
                        width: 32,
                        height: 32,
                        placeholder: (context, url) => const SizedBox(
                          width: 32,
                          height: 32,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        errorWidget: (context, url, error) => const Icon(Icons.sports_soccer),
                      ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        standing.team.shortName ?? standing.team.name,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Stats columns
              _statCell('${standing.matches}'),
              _statCell('${standing.wins}'),
              _statCell('${standing.draws}'),
              _statCell('${standing.losses}'),
              _statCell('${standing.scoresFor}'),
              _statCell('${standing.scoresAgainst}'),
              // Goal difference with color coding
              Container(
                width: 40,
                alignment: Alignment.center,
                child: Text(
                  '${standing.scoresDiff}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: standing.scoresDiff > 0
                      ? Colors.green.shade800
                      : standing.scoresDiff < 0
                        ? Colors.red.shade800
                        : Colors.grey,
                  ),
                ),
              ),
              // Points with emphasis
              Container(
                width: 48,
                alignment: Alignment.center,
                child: Text(
                  '${standing.points}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.yellow,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statCell(String text) {
    return Expanded(
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 14),
      ),
    );
  }
}

const _headerStyle = TextStyle(
  fontWeight: FontWeight.bold,
  fontSize: 14,
  color: Colors.blueAccent,
);