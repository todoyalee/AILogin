import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:dali/stat/scarppinnnng2/services/    api_service.dart';
import 'package:dali/stat/scarppinnnng2/models/Round.dart';
import 'package:dali/stat/scarppinnnng2/models/SoccerMatch.dart';
import 'package:dali/stat/scarppinnnng2/screens/hopeLast.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'dart:math';

import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:dali/stat/scarppinnnng2/models/TeamOfTheWeek.dart';
import 'package:dali/stat/scarppinnnng2/models/TeamOfWeekTeam.dart';

import 'package:dali/stat/scarppinnnng2/models/RoundDetail.dart';
import 'package:dali/stat/scarppinnnng2/services/    api_service.dart';
import 'package:cross_file/cross_file.dart';



class FixturesScreen extends StatefulWidget {
  final String tournamentId;
  final String seasonId;

  const FixturesScreen({
    required this.tournamentId,
    required this.seasonId,
  });

  @override
  _FixturesScreenState createState() => _FixturesScreenState();
}

class _FixturesScreenState extends State<FixturesScreen>
    with SingleTickerProviderStateMixin {
  late final ApiService _apiService;
  late Future<List<Round>> _roundsFuture;
  List<SoccerMatch> _matches = [];
  Round? _selectedRound;
  bool _isLoadingMatches = false;
  String? _errorMessage;
    final GlobalKey _fieldKey = GlobalKey();

  late AnimationController _animationController;
  late Animation<double> _ballAnimation;

  @override
  void initState() {
    super.initState();
    _apiService = ApiService();
    _loadRounds();
    
    // Football animation controller
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    
    _ballAnimation = Tween<double>(begin: -5, end: 5).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _saveFieldToGallery() async {
    try {
      final boundary = _fieldKey.currentContext?.findRenderObject();
      
      if (boundary == null || boundary is! RenderRepaintBoundary) {
        throw Exception('RenderRepaintBoundary not found. '
            'Is your widget wrapped in RepaintBoundary?');
      }

      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      
      if (byteData == null) throw Exception('Failed to get image bytes');
      
      final pngBytes = byteData.buffer.asUint8List();
      final result = await ImageGallerySaverPlus.saveImage(pngBytes);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['isSuccess'] 
              ? 'Saved to gallery!' 
              : 'Failed to save'),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }


  void _loadRounds() {
    setState(() {
      _errorMessage = null;
      _roundsFuture = _apiService.fetchRoundous(
        widget.tournamentId,
        widget.seasonId,
      );
    });
  }

  void _loadMatchesForRound(Round round) async {
    setState(() {
      _selectedRound = round;
      _isLoadingMatches = true;
      _matches = [];
      _errorMessage = null;
    });

    try {
      final matches = await _apiService.fetchMatchessForRound(
        widget.tournamentId,
        widget.seasonId,
        round.stageId,
        round.name,
      );

      setState(() {
        _matches = matches;
        _isLoadingMatches = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingMatches = false;
        _errorMessage = 'Failed to load matches: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: _ballAnimation,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, _ballAnimation.value),
                  child: Icon(
                    Icons.sports_soccer,
                    color: Colors.yellow[700],
                    size: 28,
                  ),
                );
              },
            ),
            const SizedBox(width: 12),
            const Text(
              'Fixtures',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        backgroundColor: Colors.green[800],
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.yellow),
            onPressed: _loadRounds,
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0D3B2A), Color(0xFF1A5D3E)],
          ),
        ),
        child: Column(
          children: [
            // Error message  
            if (_errorMessage != null)
              Container(
                padding: const EdgeInsets.all(8),
                color: Colors.yellow[800]?.withOpacity(0.8),
                child: Row(
                  children: [
                    const Icon(Icons.warning, color: Colors.white),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            
            // Round selector
            _buildRoundSelector(),
            
            // Matches list
            Expanded(child: _buildMatchesList()),
          ],
        ),
      ),
    );
  }

  Widget _buildRoundSelector() {
    return FutureBuilder<List<Round>>(
      future: _roundsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: const Center(child: FootballLoader()),
          );
        }
        
        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Text(
                  'Could not load rounds',
                  style: TextStyle(color: Colors.yellow[300]),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: _loadRounds,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.yellow[700],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }
        
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'No rounds available',
              style: TextStyle(color: Colors.yellow[300]),
            ),
          );
        }

        final rounds = snapshot.data!;
        final currentRound = rounds.firstWhere(
          (r) => r.isCurrent,
          orElse: () => rounds.first,
        );
        
        // Initialize with current round
        if (_selectedRound == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _loadMatchesForRound(currentRound);
          });
        }

        return Container(
          height: 70,
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.3),
            border: Border(
              bottom: BorderSide(color: Colors.yellow[700]!, width: 2),
            ),
          ),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: rounds.length,
            itemBuilder: (context, index) {
              final round = rounds[index];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                child: ChoiceChip(
                  label: Text(
                    round.name,
                    style: TextStyle(
                      color: _selectedRound?.name == round.name
                          ? Colors.black
                          : Colors.yellow[300],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  selected: _selectedRound?.name == round.name,
                  onSelected: (selected) {
                    if (selected) _loadMatchesForRound(round);
                  },
                  backgroundColor: round.isCurrent 
                      ? Colors.yellow[700]!.withOpacity(0.3)
                      : Colors.transparent,
                  selectedColor: Colors.yellow[700],
                  side: BorderSide(
                    color: round.isCurrent
                        ? Colors.yellow[700]!
                        : Colors.yellow[700]!.withOpacity(0.5),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 8),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildMatchesList() {
    if (_isLoadingMatches) {
      return const Center(child: FootballLoader(size: 50));
    }
    
    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            _errorMessage!,
            style: TextStyle(color: Colors.yellow[300]),
          ),
        ),
      );
    }
    
    if (_matches.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.sentiment_dissatisfied,
              size: 48,
              color: Colors.yellow,
            ),
            const SizedBox(height: 16),
            Text(
              'No matches scheduled for this round',
              style: TextStyle(
                color: Colors.yellow[300],
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      backgroundColor: Colors.green[800],
      color: Colors.yellow,
      onRefresh: () async {
        if (_selectedRound != null) {
          _loadMatchesForRound(_selectedRound!);
        }
      },
      child: ListView.builder(
        itemCount: _matches.length,
        itemBuilder: (context, index) {
          final match = _matches[index];
          return _buildMatchTile(match);
        },
      ),
    );
  }

  Widget _buildMatchTile(SoccerMatch match) {
    final isLive = match == 'inprogress';
    
    return 
    
    GestureDetector(
      onTap: () =>  Navigator.push(
  context,
  PageRouteBuilder(
    transitionDuration: const Duration(milliseconds: 500),
    reverseTransitionDuration: const Duration(milliseconds: 500),
    pageBuilder: (_, animation, secondaryAnimation) => TeamLineupScreen(
      tournamentId: widget.tournamentId,
      seasonId: widget.seasonId,
      homeTeamId: match.homeTeamId,
      awayTeamId: match.awayTeamId,
    ),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return Stack(
        children: [
          FadeTransition(
            opacity: animation,
            child: child,
          ),
          if (animation.value < 1.0)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: const Center(
                child: FootballLoader(size: 50),
              ),
            ),
        ],
      );
    },
  ),
),

      
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.green[900]!.withOpacity(0.6),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.yellow[700]!.withOpacity(0.5),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 4,
              offset: const Offset(0, 2),
            )
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              if (isLive)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeInOut,
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'LIVE',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              if (isLive) const SizedBox(height: 8),
              Text(
                match.formattedDate,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.yellow[300],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        _buildTeamLogo(match.awayTeamLogo, match.homeTeamName),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            match.homeTeamName,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildScoreDisplay(match),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Flexible(
                          child: Text(
                            match.awayTeamName,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.end,
                            style: const TextStyle(
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _buildTeamLogo(match.awayTeamLogo, match.awayTeamName),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (match.performancePoints != null)
                LinearProgressIndicator(
                  value: match.performancePoints! / 10,
                  backgroundColor: Colors.grey[800],
                  color: Colors.yellow[700],
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(3),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTeamLogo(String? logoUrl, String teamName) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.yellow[700]!, width: 1.5),
      ),
      child: CircleAvatar(
        radius: 20,
        backgroundColor: Colors.green[800],
        backgroundImage: logoUrl != null && logoUrl.isNotEmpty
            ? NetworkImage(logoUrl) as ImageProvider
            : null,
        child: logoUrl == null || logoUrl.isEmpty
            ? Text(
                teamName.isNotEmpty ? teamName[0] : '?',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.yellow[300],
                ),
              )
            : null,
      ),
    );
  }

  Widget _buildScoreDisplay(SoccerMatch match) {
    final hasScores = match.homeScore != null && match.awayScore != null;
    final isLive = match.status == 'inprogress';
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        shape: BoxShape.rectangle,
        borderRadius: BorderRadius.circular(8),
        color: Colors.black.withOpacity(0.4),
      ),
      child: hasScores
          ? Text(
              '${match.homeScore} - ${match.awayScore}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: isLive ? Colors.yellow[700] : Colors.white,
                shadows: isLive
                    ? [
                        Shadow(
                          color: Colors.yellow[800]!,
                          blurRadius: 10,
                        ),
                      ]
                    : null,
              ),
            )
          : Text(
              'VS',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.yellow[300],
              ),
            ),
    );
  }
}

class FootballLoader extends StatefulWidget {
  final double size;

  const FootballLoader({Key? key, this.size = 24.0}) : super(key: key);

  @override
  _FootballLoaderState createState() => _FootballLoaderState();
}

class _FootballLoaderState extends State<FootballLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);

    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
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
      animation: _animation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, -10 * _animation.value),
          child: Transform.rotate(
            angle: _controller.value * 4 * 3.1416,
            child: Icon(
              Icons.sports_soccer,
              size: widget.size,
              color: Colors.yellow[700],
            ),
          ),
        );
      },
    );
  }
}