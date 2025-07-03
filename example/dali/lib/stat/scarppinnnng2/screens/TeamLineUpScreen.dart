// import 'package:flutter/material.dart';
// import 'package:sca/scarppinnnng2/services/    api_service.dart';
// import 'package:sca/scarppinnnng2/models/player.dart';

// class TeamLineupScreen extends StatefulWidget {
//   final String tournamentId;
//   final String seasonId;
//   final String homeTeamId;
//   final String awayTeamId;

//   const TeamLineupScreen({
//     required this.tournamentId,
//     required this.seasonId,
//     required this.homeTeamId,
//     required this.awayTeamId,
//   });

//   @override
//   _TeamLineupScreenState createState() => _TeamLineupScreenState();
// }

// class _TeamLineupScreenState extends State<TeamLineupScreen> {
//   late final ApiService _apiService;
//   List<Player> _homePlayers = [];
//   List<Player> _awayPlayers = [];
//   bool _isLoading = true;
//   String? _errorMessage;

//   @override
//   void initState() {
//     super.initState();
//     _apiService = ApiService();
//     _loadPlayers();
//   }

//   Future<void> _loadPlayers() async {
//     setState(() {
//       _isLoading = true;
//       _errorMessage = null;
//     });

//     try {
//       final homePlayers = await _apiService.fetchTopPlayersForTeam(
//         widget.tournamentId,
//         widget.seasonId,
//         widget.homeTeamId,
//       );

//       final awayPlayers = await _apiService.fetchTopPlayersForTeam(
//         widget.tournamentId,
//         widget.seasonId,
//         widget.awayTeamId,
//       );

//       setState(() {
//         _homePlayers = homePlayers.take(11).toList();
//         _awayPlayers = awayPlayers.take(11).toList();
//         _isLoading = false;
//       });
//     } catch (e) {
//       setState(() {
//         _isLoading = false;
//         _errorMessage = 'Failed to load players: $e';
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text(
//           'Match Lineup',
//           style: TextStyle(fontWeight: FontWeight.bold),
//         ),
//         backgroundColor: Colors.green[800],
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.refresh, color: Colors.yellow),
//             onPressed: _loadPlayers,
//           ),
//         ],
//       ),
//       body: Container(
//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//             colors: [Color(0xFF0D3B2A), Color(0xFF1A5D3E)],
//           ),
//         ),
//         child: _isLoading
//               ? const Center(child: FootballLoader(size: 50))
//             : _errorMessage != null
//                 ? Center(child: Text(_errorMessage!, style: const TextStyle(color: Colors.yellow)))
//                 : _buildPitchView(),
//       ),
//     );
//   }

//   Widget _buildPitchView() {
//     return Column(
//       children: [
//         // Team names
//         Padding(
//           padding: const EdgeInsets.symmetric(vertical: 16),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceAround,
//             children: [
//               _buildTeamHeader(widget.homeTeamId, true),
//               _buildTeamHeader(widget.awayTeamId, false),
//             ],
//           ),
//         ),
        
//         // Soccer pitch
//         Expanded(
//           child: Container(
//             margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//             decoration: BoxDecoration(
//               color: const Color(0xFF2E8B57),
//               borderRadius: BorderRadius.circular(16),
//               border: Border.all(color: Colors.white.withOpacity(0.5), width: 2),
//             ),
//             child: Stack(
//               children: [
//                 // Pitch markings
//                 _buildPitchMarkings(),
                
//                 // Home team players
//                 ..._buildPlayerPositions(_homePlayers, isHomeTeam: true),
                
//                 // Away team players
//                 ..._buildPlayerPositions(_awayPlayers, isHomeTeam: false),
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildTeamHeader(String teamId, bool isHome) {
//     // In a real app, you'd fetch actual team names from your data
//     final teamName = isHome ? "Home Team" : "Away Team";
//     return Column(
//       children: [
//         Container(
//           width: 60,
//           height: 60,
//           decoration: BoxDecoration(
//             shape: BoxShape.circle,
//             color: Colors.green[700],
//             border: Border.all(color: Colors.yellow, width: 2),
//           ),
//           child: Center(
//             child: Text(
//               teamName.split(' ').map((w) => w[0]).join(),
//               style: TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.bold,
//                 color: Colors.yellow[300],
//               ),
//             ),
//           ),
//         ),
//         const SizedBox(height: 8),
//         Text(
//           teamName,
//           style: const TextStyle(
//             color: Colors.white,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildPitchMarkings() {
//     return Column(
//       children: [
//         // Center circle
//         Center(
//           child: Container(
//             width: 100,
//             height: 100,
//             decoration: BoxDecoration(
//               shape: BoxShape.circle,
//               border: Border.all(color: Colors.white.withOpacity(0.5), width: 2),
//             ),
//           ),
//         ),
        
//         // Center line
//         Container(
//           height: 2,
//           color: Colors.white.withOpacity(0.5),
//           margin: const EdgeInsets.symmetric(vertical: 16),
//         ),
        
//         // Penalty areas - would add more markings in a real implementation
//       ],
//     );
//   }

//   List<Widget> _buildPlayerPositions(List<Player> players, {required bool isHomeTeam}) {
//     // Define positions for 4-4-2 formation
//     final positions = isHomeTeam
//         ? [
//             // Goalkeeper
//             const Alignment(0, 0.9),
//             // Defenders
//             const Alignment(-0.6, 0.7), const Alignment(-0.2, 0.7), 
//             const Alignment(0.2, 0.7), const Alignment(0.6, 0.7),
//             // Midfielders
//             const Alignment(-0.6, 0.5), const Alignment(-0.2, 0.5),
//             const Alignment(0.2, 0.5), const Alignment(0.6, 0.5),
//             // Forwards
//             const Alignment(-0.3, 0.3), const Alignment(0.3, 0.3),
//           ]
//         : [
//             // Goalkeeper
//             const Alignment(0, -0.9),
//             // Defenders
//             const Alignment(-0.6, -0.7), const Alignment(-0.2, -0.7), 
//             const Alignment(0.2, -0.7), const Alignment(0.6, -0.7),
//             // Midfielders
//             const Alignment(-0.6, -0.5), const Alignment(-0.2, -0.5),
//             const Alignment(0.2, -0.5), const Alignment(0.6, -0.5),
//             // Forwards
//             const Alignment(-0.3, -0.3), const Alignment(0.3, -0.3),
//           ];

//     return List.generate(players.length, (index) {
//       if (index >= positions.length) return Container();
      
//       return Align(
//         alignment: positions[index],
//         child: _buildPlayerCard(players[index], isHomeTeam, index),
//       );
//     });
//   }

//   Widget _buildPlayerCard(Player player, bool isHomeTeam, int positionNumber) {
//     return Tooltip(
//       message: "${player.name}\nRating: ${player.rating.toStringAsFixed(2)}",
//       child: Container(
//         width: 50,
//         height: 50,
//         decoration: BoxDecoration(
//           shape: BoxShape.circle,
//           color: isHomeTeam ? Colors.blue[800] : Colors.red[800],
//           border: Border.all(color: Colors.yellow, width: 1.5),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.5),
//               blurRadius: 4,
//               offset: const Offset(0, 2),
//             )
//           ],
//         ),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Text(
//               positionNumber == 0 ? 'GK' : '${positionNumber}',
//               style: TextStyle(
//                 fontSize: 10,
//                 color: Colors.yellow[300],
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//             const SizedBox(height: 2),
//             Text(
//               _getPlayerInitials(player.name),
//               style: const TextStyle(
//                 fontSize: 12,
//                 color: Colors.white,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   String _getPlayerInitials(String fullName) {
//     final names = fullName.split(' ');
//     if (names.length >= 2) {
//       return '${names[0][0]}${names[1][0]}';
//     } else if (fullName.isNotEmpty) {
//       return fullName.substring(0, 2).toUpperCase();
//     }
//     return '??';
//   }
// }

// // Add this Player model if you don't have it
// class Player {
//   final String id;
//   final String name;
//   final double rating;
//   final String teamId;

//   Player({
//     required this.id,
//     required this.name,
//     required this.rating,
//     required this.teamId,
//   });
// }

// // Keep your existing FootballLoader widget