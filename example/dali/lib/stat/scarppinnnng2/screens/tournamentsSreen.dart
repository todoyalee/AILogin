import 'package:flutter/material.dart';
import 'package:dali/stat/scarppinnnng2/models/tournaments.dart';
import 'package:dali/stat/scarppinnnng2/screens/seasons_screen.dart';
import 'package:dali/stat/scarppinnnng2/screens/FootballTransition.dart';
import 'package:dali/stat/scarppinnnng2/screens/animations/one.dart';


import 'package:dali/stat/scarppinnnng2/services/    api_service.dart';

class TournamentsScreen extends StatelessWidget {
  final String categoryId;
  final String categoryName;

  const TournamentsScreen({
    super.key,
    required this.categoryId,
    required this.categoryName,
  });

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
              title: Text(categoryName,style: TextStyle(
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
              titlePadding: const EdgeInsets.only(bottom: 34),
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
          
          // Content area
          FutureBuilder<List<Tournament>>(
            future: ApiService().fetchTournaments(categoryId),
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
                          'Loading Tournaments',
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
                            'Failed to load tournaments:\n${snapshot.error}',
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
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => 
                                
                                TournamentsScreen(
                                  categoryId: categoryId,
                                  categoryName: categoryName,
                                ),
                              ),
                            );
                          },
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
                        Icon(Icons.search_off, size: 48, color: Colors.grey.shade400),
                        const SizedBox(height: 16),
                        const Text(
                          'No tournaments available',
                          style: TextStyle(fontSize: 18),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final tournaments = snapshot.data!;
              return SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _buildTournamentCard(context, tournaments[index]),
                    childCount: tournaments.length,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  

  Widget _buildTournamentCard(BuildContext context, Tournament tournament) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      child: Card(
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {

Navigator.push(
  context,
  PageRouteBuilder(
    transitionDuration: const Duration(milliseconds: 300),
    reverseTransitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (_, animation, secondaryAnimation) => SeasonsScreen(
      tournamentId: tournament.id,
      tournamentName: tournament.name,
    ),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return Stack(
        children: [
          FadeTransition(
            opacity: animation,
            child: child,
          ),
          if (animation.value < 1.0)
            const Center(
              child: FootballLoader(size: 40),
            ),
        ],
      );
    },
  ),
);



            // Navigator.push(
            //   context,
            //   MaterialPageRoute(
            //     builder: (context) => SeasonsScreen(
            //       tournamentId: tournament.id,
            //       tournamentName: tournament.name,
            //     ),
            //   ),
            // );
          },
          splashFactory: InkRipple.splashFactory,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                colors: [
                  Colors.yellow.shade50,
                  Colors.yellow.shade100,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.yellow.withOpacity(0.2),
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        )
                      ],
                    ),
                    child: Icon(
                      Icons.emoji_events,
                      color: Colors.amber.shade700,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Text(
                      tournament.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.yellow.shade800,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}