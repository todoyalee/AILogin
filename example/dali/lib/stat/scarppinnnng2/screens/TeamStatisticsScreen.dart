// import 'package:flutter/material.dart';
// import '../models/team_statistics.dart';
// import '../services/    api_service.dart';

// class TeamStatisticsScreen extends StatefulWidget {
//   final String teamId;
//   final String tournamentId;
//   final String seasonId;

//   const TeamStatisticsScreen({
//     super.key,
//     required this.teamId,
//     required this.tournamentId,
//     required this.seasonId,
//   });

//   @override
//   State<TeamStatisticsScreen> createState() => _TeamStatisticsScreenState();
// }

// class _TeamStatisticsScreenState extends State<TeamStatisticsScreen> {
//   late Future<TeamStatistics?> _futureStats;

//   @override
//   void initState() {
//     super.initState();
//     _futureStats = ApiService().fetchTeamStatistics(
//       teamId: widget.teamId,
//       tournamentId: widget.tournamentId,
//       seasonId: widget.seasonId,
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Team Statistics"),
//         centerTitle: true,
//         flexibleSpace: Container(
//           decoration: const BoxDecoration(
//             gradient: LinearGradient(
//               colors: [Colors.deepPurple, Colors.purple],
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//             ),
//           ),
//         ),
//       ),
//       body: Container(
//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//             colors: [Colors.white, Color(0xFFF5F0FF)],
//           ),
//         ),
//         child: FutureBuilder<TeamStatistics?>(
//           future: _futureStats,
//           builder: (context, snapshot) {
//             if (snapshot.connectionState == ConnectionState.waiting) {
//               return _buildLoadingIndicator();
//             } else if (snapshot.hasError || snapshot.data == null) {
//               return _buildErrorWidget();
//             }

//             final stats = snapshot.data!;
//             final statGroups = [
//               _buildOffensiveStats(stats),
//               _buildDefensiveStats(stats),
//               _buildDisciplineStats(stats),
//               _buildOtherStats(stats),
//             ];

//             return ListView.separated(
//               padding: const EdgeInsets.all(16),
//               itemCount: statGroups.length,
//               separatorBuilder: (context, index) => const SizedBox(height: 20),
//               itemBuilder: (context, index) => statGroups[index],
//             );
//           },
//         ),
//       ),
//     );
//   }

//   Widget _buildLoadingIndicator() {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           CircularProgressIndicator(
//             valueColor: AlwaysStoppedAnimation<Color>(Colors.deepPurple),
//           ),
//           const SizedBox(height: 20),
//           const Text(
//             "Loading team statistics...",
//             style: TextStyle(fontSize: 16, color: Colors.deepPurple),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildErrorWidget() {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Icon(Icons.error_outline, size: 48, color: Colors.red[400]),
//           const SizedBox(height: 20),
//           const Text(
//             "Failed to load statistics",
//             style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
//           ),
//           const SizedBox(height: 10),
//           const Text(
//             "Please check your connection and try again",
//             textAlign: TextAlign.center,
//           ),
//           const SizedBox(height: 20),
//           ElevatedButton(
//             onPressed: () => setState(() {
//               _futureStats = ApiService().fetchTeamStatistics(
//                 teamId: widget.teamId,
//                 tournamentId: widget.tournamentId,
//                 seasonId: widget.seasonId,
//               );
//             }),
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.deepPurple,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//             ),
//             child: const Text(
//               "Retry",
//               style: TextStyle(color: Colors.white),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildOffensiveStats(TeamStatistics stats) {
//     return _buildStatSection(
//       title: "Offensive Stats",
//       icon: Icons.sports_soccer,
//       stats: [
//         _buildStatItem("Goals", stats.goals, Colors.green),
//         _buildStatItem("Assists", stats.assists, Colors.green[700]!),
//         _buildStatItem("Shots", stats.shots, Colors.blue),
//         _buildStatItem("Shots on Target", stats.shotsOnTarget, Colors.blue[700]!),
//         _buildStatItem("Key Passes", stats.keyPasses, Colors.purple),
//         _buildStatItem("Crosses", stats.crosses, Colors.purple[700]!),
//         _buildPercentageItem("Crosses Accuracy", stats.crossesAccuracy),
//         _buildStatItem("Long Balls", stats.longBalls, Colors.teal),
//         _buildPercentageItem("Long Balls Accuracy", stats.longBallsAccuracy),
//       ],
//     );
//   }

//   Widget _buildDefensiveStats(TeamStatistics stats) {
//     return _buildStatSection(
//       title: "Defensive Stats",
//       icon: Icons.shield,
//       stats: [
//         _buildStatItem("Tackles", stats.tackles, Colors.orange),
//         _buildStatItem("Clearances", stats.clearances, Colors.orange[800]!),
//         _buildStatItem("Interceptions", stats.interceptions, Colors.amber),
//         _buildStatItem("Blocked Shots", stats.blockedShots, Colors.amber[700]!),
//       ],
//     );
//   }

//   Widget _buildDisciplineStats(TeamStatistics stats) {
//     return _buildStatSection(
//       title: "Discipline",
//       icon: Icons.gavel,
//       stats: [
//         _buildStatItem("Yellow Cards", stats.yellowCards, Colors.yellow[700]!),
//         _buildStatItem("Red Cards", stats.redCards, Colors.red),
//         _buildStatItem("Yellow to Red", stats.yellow2redCards, Colors.red[800]!),
//         _buildStatItem("Fouls", stats.fouls, Colors.brown),
//         _buildStatItem("Was Fouled", stats.wasFouled, Colors.brown[400]!),
//         _buildStatItem("Offsides", stats.offsides, Colors.grey),
//       ],
//     );
//   }

//   Widget _buildOtherStats(TeamStatistics stats) {
//     return _buildStatSection(
//       title: "Other Stats",
//       icon: Icons.analytics,
//       stats: [
//         _buildStatItem("Matches", stats.matches, Colors.indigo),
//         _buildPercentageItem("Ball Possession", stats.ballPossession),
//         _buildStatItem("Passes", stats.passes, Colors.blueGrey),
//         _buildPercentageItem("Pass Accuracy", stats.passesAccuracy),
//         _buildStatItem("Fast Break Goals", stats.fastbreakGoals, Colors.cyan),
//         _buildStatItem("Corner Kicks", stats.cornerKicks, Colors.deepOrange),
//         _buildStatItem("Freekick Goals", stats.freekickGoals, Colors.deepPurple),
//       ],
//     );
//   }

//   Widget _buildStatSection({
//     required String title,
//     required IconData icon,
//     required List<Widget> stats,
//   }) {
//     return Card(
//       elevation: 4,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(16),
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 Icon(icon, color: Colors.deepPurple),
//                 const SizedBox(width: 10),
//                 Text(
//                   title,
//                   style: const TextStyle(
//                     fontSize: 20,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.deepPurple,
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 16),
//             Wrap(
//               spacing: 16,
//               runSpacing: 16,
//               children: stats,
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildStatItem(String title, int value, Color color) {
//     return Container(
//       width: 150,
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: color.withOpacity(0.3)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             title,
//             style: TextStyle(
//               fontSize: 14,
//               color: Colors.grey[700],
//             ),
//           ),
//           const SizedBox(height: 8),
//           Row(
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(6),
//                 decoration: BoxDecoration(
//                   color: color.withOpacity(0.2),
//                   shape: BoxShape.circle,
//                 ),
//                 child: Icon(
//                   Icons.trending_up,
//                   size: 18,
//                   color: color,
//                 ),
//               ),
//               const SizedBox(width: 8),
//               Text(
//                 value.toString(),
//                 style: TextStyle(
//                   fontSize: 24,
//                   fontWeight: FontWeight.bold,
//                   color: color,
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildPercentageItem(String title, int value) {
//     final color = _getPercentageColor(value);
    
//     return Container(
//       width: 150,
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: color.withOpacity(0.3)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             title,
//             style: TextStyle(
//               fontSize: 14,
//               color: Colors.grey[700],
//             ),
//           ),
//           const SizedBox(height: 8),
//           Text(
//             "$value%",
//             style: TextStyle(
//               fontSize: 24,
//               fontWeight: FontWeight.bold,
//               color: color,
//             ),
//           ),
//           const SizedBox(height: 8),
//           LinearProgressIndicator(
//             value: value / 100,
//             backgroundColor: Colors.grey[300],
//             color: color,
//             minHeight: 6,
//             borderRadius: BorderRadius.circular(3),
//           ),
//           const SizedBox(height: 4),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.end,
//             children: [
//               Text(
//                 _getPercentageRating(value),
//                 style: TextStyle(
//                   fontSize: 12,
//                   color: color,
//                   fontWeight: FontWeight.w500,
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Color _getPercentageColor(int value) {
//     if (value >= 80) return Colors.green;
//     if (value >= 60) return Colors.blue;
//     if (value >= 40) return Colors.orange;
//     return Colors.red;
//   }

//   String _getPercentageRating(int value) {
//     if (value >= 80) return "Excellent";
//     if (value >= 60) return "Good";
//     if (value >= 40) return "Average";
//     return "Needs Improvement";
//   }
// }