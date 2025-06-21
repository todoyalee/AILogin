import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class MatchAnalysisScreen extends StatefulWidget {
  final String matchId;

  const MatchAnalysisScreen({Key? key, required this.matchId}) : super(key: key);

  @override
  _MatchAnalysisScreenState createState() => _MatchAnalysisScreenState();
}

class _MatchAnalysisScreenState extends State<MatchAnalysisScreen> {
  VideoPlayerController? _controller;
  bool _showPlayerControls = false;
  Player? selectedPlayer;
  final List<Player> players = [];
  Drawing currentDrawing = Drawing(points: [], color: Colors.white, strokeWidth: 3);
  final List<Drawing> drawings = [];
  bool isDrawing = false;
  Color currentDrawingColor = Colors.white;
  double currentStrokeWidth = 3;
  EditorMode _mode = EditorMode.draw;
  bool isFrameByFrame = false;
  final List<double> frameTimes = [];
  int currentFrame = 0;
  double playbackSpeed = 1.0;

  @override
  void initState() {
    super.initState();
    _initializeVideoPlayer();
  }

  void _initializeVideoPlayer() async {
    // In a real app, this would come from your match data
    _controller = VideoPlayerController.network(
        'https://example.com/football_match.mp4')
      ..initialize().then((_) {
        setState(() {});
        _controller!.play();
      });
  }

  void startDrawing(Offset position) {
    setState(() {
      isDrawing = true;
      currentDrawing = Drawing(
        points: [position],
        color: currentDrawingColor,
        strokeWidth: currentStrokeWidth,
      );
    });
  }

  void updateDrawing(Offset position) {
    setState(() {
      currentDrawing.points.add(position);
    });
  }

  void endDrawing() {
    setState(() {
      isDrawing = false;
      drawings.add(currentDrawing);
      currentDrawing = Drawing(
        points: [],
        color: currentDrawingColor,
        strokeWidth: currentStrokeWidth,
      );
    });
  }

  void addPlayer() {
    setState(() {
      players.add(Player(
        position: const Offset(100, 100),
        size: 40,
        jerseyColor: Colors.blue,
        startTime: _controller?.value.position.inSeconds.toDouble() ?? 0,
        endTime: (_controller?.value.position.inSeconds.toDouble() ?? 0) + 10,
      ));
    });
  }

  void addArrow() {
    // Arrow implementation would go here
  }

  void _updatePlayerPosition(Offset position) {
    setState(() {
      if (selectedPlayer != null) {
        final index = players.indexOf(selectedPlayer!);
        players[index] = selectedPlayer!.copyWith(position: position);
        selectedPlayer = players[index];
      }
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A1E12),
      appBar: AppBar(
        title: const Text('Match Analysis'),
        backgroundColor: const Color(0xFF1E5631),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.speed),
            onPressed: () {
              setState(() {
                isFrameByFrame = !isFrameByFrame;
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: () {
              // Save analysis implementation
            },
          ),
        ],
      ),
      body: _controller == null || !_controller!.value.isInitialized
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                GestureDetector(
                  onPanStart: (details) {
                    if (_mode == EditorMode.draw) {
                      startDrawing(details.localPosition);
                    }
                  },
                  onPanUpdate: (details) {
                    if (_mode == EditorMode.draw && isDrawing) {
                      updateDrawing(details.localPosition);
                    } else if (_mode == EditorMode.movePlayer && selectedPlayer != null) {
                      _updatePlayerPosition(details.localPosition);
                    }
                  },
                  onPanEnd: (details) {
                    endDrawing();
                  },
                  child: Stack(
                    children: [
                      AspectRatio(
                        aspectRatio: _controller!.value.aspectRatio,
                        child: VideoPlayer(_controller!),
                      ),
                      // Football field overlay
                      IgnorePointer(
                        child: Opacity(
                          opacity: 0.2,
                          child: CustomPaint(
                            painter: _PitchLinesPainter(),
                            size: Size.infinite,
                          ),
                        ),
                      ),
                      // Drawings overlay
                      CustomPaint(
                        painter: DrawingPainter(
                          currentDrawing: currentDrawing,
                          drawings: drawings,
                          currentTime: _controller?.value.position.inSeconds.toDouble() ?? 0,
                          color: currentDrawingColor,
                          strokeWidth: currentStrokeWidth,
                        ),
                      ),
                      // Players
                      ...players.map((player) {
                        final bool isActive =
                            (_controller?.value.position.inSeconds.toDouble() ?? 0) >=
                                    player.startTime &&
                                (_controller?.value.position.inSeconds.toDouble() ?? 0) <=
                                    player.endTime;

                        if (!isActive) return const SizedBox.shrink();

                        return Positioned(
                          left: player.position.dx - player.size / 2,
                          top: player.position.dy - player.size / 2,
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedPlayer = player;
                                _mode = EditorMode.movePlayer;
                              });
                            },
                            child: Container(
                              width: player.size,
                              height: player.size,
                              decoration: BoxDecoration(
                                color: player.jerseyColor,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: selectedPlayer == player
                                      ? Colors.yellow
                                      : Colors.white,
                                  width: 2,
                                ),
                              ),
                              child: const Icon(Icons.person, color: Colors.white),
                            ),
                          ),
                        );
                      }).toList(),
                    ],
                  ),
                ),
                // Frame counter
                if (isFrameByFrame && frameTimes.isNotEmpty)
                  Positioned(
                    top: 20,
                    left: 20,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Frame: $currentFrame/${frameTimes.length - 1}\n'
                        'Time: ${frameTimes[currentFrame].toStringAsFixed(2)}s',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                // Drawing controls
                Positioned(
                  bottom: 60,
                  left: 0,
                  right: 0,
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildToolButton(
                          icon: Icons.edit,
                          label: 'Draw',
                          isActive: _mode == EditorMode.draw,
                          onPressed: () => setState(() => _mode = EditorMode.draw),
                        ),
                        _buildToolButton(
                          icon: Icons.person,
                          label: 'Player',
                          isActive: _mode == EditorMode.movePlayer,
                          onPressed: () => setState(() => _mode = EditorMode.movePlayer),
                        ),
                        _buildToolButton(
                          icon: Icons.arrow_forward,
                          label: 'Arrow',
                          onPressed: addArrow,
                        ),
                        _buildToolButton(
                          icon: Icons.brush,
                          label: 'Color',
                          onPressed: _showColorPicker,
                        ),
                        _buildToolButton(
                          icon: Icons.line_weight,
                          label: 'Width',
                          onPressed: _showWidthSelector,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
      // Playback controls
      bottomNavigationBar: _controller == null || !_controller!.value.isInitialized
          ? null
          : Container(
              height: 80,
              color: Colors.black.withOpacity(0.8),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                children: [
                  VideoProgressIndicator(
                    _controller!,
                    allowScrubbing: true,
                    colors: const VideoProgressColors(
                      playedColor: Color(0xFF4CAF50),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: Icon(
                          _controller!.value.isPlaying
                              ? Icons.pause
                              : Icons.play_arrow,
                          color: Colors.white,
                        ),
                        onPressed: () => setState(() {
                          _controller!.value.isPlaying
                              ? _controller!.pause()
                              : _controller!.play();
                        }),
                      ),
                      Text(
                        '${_controller!.value.position.toString().split('.')[0]} / '
                        '${_controller!.value.duration.toString().split('.')[0]}',
                        style: const TextStyle(color: Colors.white),
                      ),
                      DropdownButton<double>(
                        value: playbackSpeed,
                        dropdownColor: const Color(0xFF1E5631),
                        items: [0.25, 0.5, 0.75, 1.0, 1.5, 2.0].map((e) {
                          return DropdownMenuItem<double>(
                            value: e,
                            child: Text(
                              "${e}x",
                              style: const TextStyle(color: Colors.white),
                            ),
                          );
                        }).toList(),
                        onChanged: (v) => v != null ? setState(() {
                          playbackSpeed = v;
                          _controller!.setPlaybackSpeed(v);
                        }) : null,
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildToolButton({
    required IconData icon,
    required String label,
    VoidCallback? onPressed,
    bool isActive = false,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: Icon(icon,
              color: isActive ? const Color(0xFF4CAF50) : Colors.white),
          onPressed: onPressed,
        ),
        Text(label,
            style: TextStyle(
                color: isActive ? const Color(0xFF4CAF50) : Colors.white,
                fontSize: 12)),
      ],
    );
  }

  void _showColorPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E5631),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Drawing Color',
                  style: TextStyle(color: Colors.white, fontSize: 18)),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                children: [
                  _buildColorOption(Colors.white),
                  _buildColorOption(Colors.red),
                  _buildColorOption(Colors.yellow),
                  _buildColorOption(const Color(0xFF4CAF50)),
                  _buildColorOption(Colors.blue),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildColorOption(Color color) {
    return GestureDetector(
      onTap: () {
        setState(() => currentDrawingColor = color);
        Navigator.pop(context);
      },
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
              color: currentDrawingColor == color
                  ? Colors.white
                  : Colors.transparent,
              width: 2),
        ),
      ),
    );
  }

  void _showWidthSelector() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E5631),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Stroke Width',
                  style: TextStyle(color: Colors.white, fontSize: 18)),
              const SizedBox(height: 16),
              Slider(
                value: currentStrokeWidth,
                min: 1,
                max: 10,
                divisions: 9,
                activeColor: const Color(0xFF4CAF50),
                inactiveColor: Colors.white30,
                onChanged: (value) {
                  setState(() => currentStrokeWidth = value);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

// Supporting classes and enums
enum EditorMode { draw, movePlayer }

class Player {
  final Offset position;
  final double size;
  final Color jerseyColor;
  final double startTime;
  final double endTime;

  Player({
    required this.position,
    required this.size,
    required this.jerseyColor,
    required this.startTime,
    required this.endTime,
  });

  Player copyWith({
    Offset? position,
    double? size,
    Color? jerseyColor,
    double? startTime,
    double? endTime,
  }) {
    return Player(
      position: position ?? this.position,
      size: size ?? this.size,
      jerseyColor: jerseyColor ?? this.jerseyColor,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
    );
  }
}

class Drawing {
  List<Offset> points;
  Color color;
  double strokeWidth;

  Drawing({
    required this.points,
    required this.color,
    required this.strokeWidth,
  });
}

class DrawingPainter extends CustomPainter {
  final Drawing currentDrawing;
  final List<Drawing> drawings;
  final double currentTime;
  final Color color;
  final double strokeWidth;

  DrawingPainter({
    required this.currentDrawing,
    required this.drawings,
    required this.currentTime,
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Draw all saved drawings
    for (final drawing in drawings) {
      final paint = Paint()
        ..color = drawing.color
        ..strokeWidth = drawing.strokeWidth
        ..strokeCap = StrokeCap.round;

      for (int i = 0; i < drawing.points.length - 1; i++) {
        canvas.drawLine(drawing.points[i], drawing.points[i + 1], paint);
      }
    }

    // Draw current drawing
    if (currentDrawing.points.isNotEmpty) {
      final paint = Paint()
        ..color = currentDrawing.color
        ..strokeWidth = currentDrawing.strokeWidth
        ..strokeCap = StrokeCap.round;

      for (int i = 0; i < currentDrawing.points.length - 1; i++) {
        canvas.drawLine(
            currentDrawing.points[i], currentDrawing.points[i + 1], paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _PitchLinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    // Draw center circle
    canvas.drawCircle(Offset(size.width / 2, size.height / 2), 80, paint);

    // Draw halfway line
    canvas.drawLine(
        Offset(size.width / 2, 0), Offset(size.width / 2, size.height), paint);

    // Draw center spot
    canvas.drawCircle(Offset(size.width / 2, size.height / 2), 5,
        paint..style = PaintingStyle.fill);

    // Draw penalty arcs
    Path path = Path();
    path.arcTo(
      Rect.fromCircle(center: Offset(size.width / 2, 80), radius: 60),
      -3.14 / 2,
      3.14,
      false,
    );
    canvas.drawPath(path, paint);

    path = Path();
    path.arcTo(
      Rect.fromCircle(
          center: Offset(size.width / 2, size.height - 80), radius: 60),
      3.14 / 2,
      3.14,
      false,
    );
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}