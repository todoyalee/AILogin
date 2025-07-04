import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:dali/stat/scarppinnnng2/models/PlayerDetail.dart';
import 'package:http/http.dart' as http;
import 'package:lottie/lottie.dart';

class PlayerDetailScreen extends StatefulWidget {
  final String playerId;

  const PlayerDetailScreen({super.key, required this.playerId});

  @override
  State<PlayerDetailScreen> createState() => _PlayerDetailScreenState();
}

class _PlayerDetailScreenState extends State<PlayerDetailScreen>
    with SingleTickerProviderStateMixin {
  late Future<Player> _playerFuture;
  late AnimationController _controller;
  late Animation<double> _opacityAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _playerFuture = _fetchPlayer();
    
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    
    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.5, curve: Curves.easeInOut),
      ),
    );
    
    _scaleAnimation = Tween<double>(begin: 0.95, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.3, 1.0, curve: Curves.easeOutBack),
      ),
    );
    
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<Player> _fetchPlayer() async {
    final response = await http.get(
      Uri.parse('https://api2.uniscore.cc/api/v1/player/${widget.playerId}'),
      headers: {'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      final playerData = jsonData['data']['player'];

      if (playerData is! Map<String, dynamic>) {
        throw const FormatException('Invalid player data format');
      }

      return Player.fromJson(playerData);
    } else if (response.statusCode >= 400 && response.statusCode < 500) {
      throw Exception('Player not found (${response.statusCode})');
    } else {
      throw Exception('Server error (${response.statusCode})');
    }
  }

  Future<void> _refreshData() async {
    setState(() {
      _playerFuture = _fetchPlayer();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<Player>(
        future: _playerFuture,
        builder: (context, snapshot) {
          final isLoaded = snapshot.connectionState == ConnectionState.done;
          final hasError = snapshot.hasError;
          
          return AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Stack(
                children: [
                  // Background with football field texture
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.yellow[800]!.withOpacity(0.05),
                            Colors.yellow[50]!,
                          ],
                        ),
                      ),
                      child: Opacity(
                        opacity: 0.15,
                        child: Image.asset(
                          'assets/images/one.jpg', // Add this to your assets
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  
                  // Main content
                  CustomScrollView(
                    slivers: [
                      SliverAppBar(
                        expandedHeight: 220.0,
                        floating: false,
                        pinned: true,
                        backgroundColor: Colors.yellow[800],
                        flexibleSpace: FlexibleSpaceBar(
                          title: Text(
                            // snapshot.data?.name ?? 'Player Profile',
                            ''
,                            
                            style: const TextStyle(
                              fontSize: 16.0,
                              fontWeight: FontWeight.bold,
                              shadows: [
                                Shadow(
                                  blurRadius: 4.0,
                                  color: Colors.black45,
                                  offset: Offset(1, 1),
                                )
                              ],
                            ),
                          ),
                          background: Stack(
                            fit: StackFit.expand,
                            children: [
                              // Football field pattern
                              Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.yellow[800]!,
                                      Colors.yellow[600]!,
                                    ],
                                  ),
                                ),
                                child: Opacity(
                                  opacity: 0.2,
                                  child: Image.asset(
                                    'assets/images/one.jpg', // Add this to your assets
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              
                              // Player silhouette
                              Positioned(
                                bottom: 0,
                                right: 20,
                                child: Opacity(
                                  opacity: 0.3,
                                  child: Lottie.asset(
                                    'assets/images/playerr.json', // Add football player animation
                                    width: 180,
                                    height: 180,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        actions: [
                          IconButton(
                            icon: const Icon(Icons.refresh),
                            onPressed: _refreshData,
                            tooltip: 'Refresh',
                          ),
                        ],
                      ),
                      
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: AnimatedOpacity(
                            opacity: isLoaded && !hasError ? _opacityAnimation.value : 1.0,
                            duration: const Duration(milliseconds: 500),
                            child: AnimatedScale(
                              scale: isLoaded && !hasError ? _scaleAnimation.value : 1.0,
                              duration: const Duration(milliseconds: 700),
                              child: _buildContent(snapshot),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  
                  // Loading overlay
                  if (snapshot.connectionState == ConnectionState.waiting)
                    Container(
                      color: Colors.black.withOpacity(0.3),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Lottie.asset(
                                                          'assets/images/p2.json', // Add football player animation
// Add football loading animation
                              width: 120,
                              height: 120,
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Loading player data...',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildContent(AsyncSnapshot<Player> snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const SizedBox.shrink();
    }

    if (snapshot.hasError) {
      return _buildErrorState(snapshot.error!);
    }

    final player = snapshot.data!;
    return _buildPlayerDetails(player);
  }

  Widget _buildErrorState(Object error) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          // Lottie.asset(
          //   'assets/error_animation.json', // Add error animation
          //   width: 120,
          //   height: 120,
          // ),
          const SizedBox(height: 20),
          Text(
            'Error loading player data',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.yellow[800],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            error.toString(),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.red,
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
            onPressed: _refreshData,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.yellow[700],
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayerDetails(Player player) {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.yellow[50]!,
              Colors.white,
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Player header with avatar and stats
              Center(
                child: Column(
                  children: [
                    _buildPlayerAvatar(player),
                    const SizedBox(height: 16),
                    Text(
                        player.name,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (player.team != null)
                      Text(
                        player.team!.name,
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.yellow[800],
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              const Divider(height: 1, thickness: 1),
              const SizedBox(height: 24),
              
              // Player details
              _buildDetailRow(Icons.sports_soccer, 'Position', player.position),
              _buildDetailRow(Icons.tag, 'Shirt Number', 
                  player.shirtNumber?.toString() ?? 'N/A'),
              _buildDetailRow(Icons.flag, 'Nationality', 
                  player.nationality?.name ?? 'Unknown'),
              _buildDetailRow(Icons.cake, 'Date of Birth', 
                  player.dateOfBirth != null 
                    ? DateFormat('dd MMM yyyy').format(player.dateOfBirth!) 
                    : 'Unknown'),
              _buildDetailRow(Icons.height, 'Height', 
                  player.height != null ? '${player.height} cm' : 'Unknown'),
              _buildDetailRow(Icons.directions_run, 'Preferred Foot', 
                  player.preferredFoot ?? 'Unknown'),
              _buildDetailRow(Icons.attach_money, 'Market Value', 
                  player.marketValue != null 
                    ? '\$${NumberFormat('#,##0').format(player.marketValue)}' 
                    : 'Unknown'),
              _buildDetailRow(Icons.groups, 'Team', 
                  player.team?.name ?? 'Unknown'),
              
              // Football stats
              const SizedBox(height: 24),
              const Divider(height: 1, thickness: 1),
              const SizedBox(height: 24),
              const Center(
                child: Text(
                  'Performance Stats',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _buildStatsRow(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlayerAvatar(Player player) {
    final initials = _getInitials(player.name);
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [
            Colors.yellow[700]!,
            Colors.yellow[900]!,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Football pattern
          // Opacity(
          //   opacity: 0.3,
          //   child: Image.asset(
          //     'images/one.jpg',
          //     width: 100,
          //     height: 100,
          //   ),
          // ),
          
          // Initials
          Text(
            initials,
            style: const TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              shadows: [
                Shadow(
                  blurRadius: 4.0,
                  color: Colors.black45,
                  offset: Offset(1, 1),
                )
              ],
            ),
          ),
          
          // Jersey number
          if (player.shirtNumber != null && player.shirtNumber! > 0)
            Positioned(
              bottom: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  player.shirtNumber.toString(),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.yellow[800],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildStatCircle('Goals', '12', Icons.sports_score),
        _buildStatCircle('Assists', '8', Icons.assistant),
        _buildStatCircle('Rating', '7.8', Icons.star),
      ],
    );
  }

  Widget _buildStatCircle(String title, String value, IconData icon) {
    return Column(
      children: [
        Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.yellow[700]!,
              width: 2,
            ),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: Colors.yellow[700], size: 24),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.yellow[800],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[700],
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  String _getInitials(String name) {
    final parts = name.split(' ');
    if (parts.length > 1) {
      return '${parts[0][0]}${parts[1][0]}';
    } else if (name.isNotEmpty) {
      return name[0];
    }
    return '?';
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.yellow[100],
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 20, color: Colors.yellow[800]),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}