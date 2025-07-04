import 'dart:async';
import 'dart:ui' as ui;
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:path_provider/path_provider.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:file_picker/file_picker.dart';
// import 'package:saver_gallery/saver_gallery.dart';
import 'dart:io';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:math' as math;
import 'dart:ui' as ui;

enum EditorMode { draw, movePlayer, idle }
enum DrawingType { freehand, arrow }


class ArrowOverlay {
  Offset start;
  Offset end;
  Color color;
  double thickness;
  bool isSelected;

  ArrowOverlay({
    required this.start,
    required this.end,
    this.color = Colors.red,
    this.thickness = 4.0,
    this.isSelected = false,
  });
}

class ArrowFigure {
  Offset position;
  double startTime;
  double endTime;
  double size;
  double rotation; // angle in radians

  ArrowFigure({
    required this.position,
    required this.startTime,
    required this.endTime,
    this.size = 50,
    this.rotation = 0,
  });

  ArrowFigure copyWith({
    Offset? position,
    double? startTime,
    double? endTime,
    double? size,
    double? rotation,
  }) {
    return ArrowFigure(
      position: position ?? this.position,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      size: size ?? this.size,
      rotation: rotation ?? this.rotation,
    );
  }
}


class PlayerFigure {
  Offset position;
  final double startTime, endTime;
  final int playerNumber;
  final Color jerseyColor;
  final bool isMoving;
  final Offset? moveTarget;
  final double size;

  PlayerFigure({
    required this.position,
    required this.startTime,
    required this.endTime,
    required this.playerNumber,
    this.jerseyColor = Colors.blue,
    this.isMoving = false,
    this.moveTarget,
    this.size = 50.0,
  });

  PlayerFigure copyWith({
    Offset? position,
    double? startTime,
    double? endTime,
    int? playerNumber,
    Color? jerseyColor,
    bool? isMoving,
    Offset? moveTarget,
    double? size,
  }) {
    return PlayerFigure(
      position: position ?? this.position,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      playerNumber: playerNumber ?? this.playerNumber,
      jerseyColor: jerseyColor ?? this.jerseyColor,
      isMoving: isMoving ?? this.isMoving,
      moveTarget: moveTarget ?? this.moveTarget,
      size: size ?? this.size,
    );
  }
}

class DrawingElement {
  final List<Offset> points;
  final double startTime, endTime;
  final Color color;
  final double strokeWidth;
    final DrawingType type;
      final DateTime createdAt; // 👈 Add this



  DrawingElement({
    required this.points,
    required this.startTime,
    required this.endTime,
    this.color = Colors.red,
    this.strokeWidth = 3.0,
      required this.type, required DateTime createdAt,        

  }) : createdAt = DateTime.now();
}

class VE2 extends StatefulWidget {
  @override
  State createState() => _VE2State();
}

class _VE2State extends State<VE2> {
  VideoPlayerController? _controller;
  String? _videoPath;
  List<PlayerFigure> players = [];
  List<DrawingElement> drawings = [];
  List<Offset> currentDrawing = [];
List<ArrowOverlay> arrows = [];
  double playbackSpeed = 1.0;
  bool isFrameByFrame = false;
  int currentFrame = 0;
  double frameDuration = 1/30;
  List<double> frameTimes = [];
  PlayerFigure? selectedPlayer;
  bool isDrawing = false;
  Color currentDrawingColor = Colors.red;
  double currentStrokeWidth = 3.0;
  int nextPlayerNumber = 1;
  bool showPlayerControls = false;
Timer? _videoRefreshTimer;
EditorMode _mode = EditorMode.idle;



@override
void initState() {
  super.initState();

  _videoRefreshTimer = Timer.periodic(Duration(milliseconds: 100), (_) {
    if (_controller != null &&
        _controller!.value.isInitialized &&
        _controller!.value.isPlaying) {
      setState(() {}); 
    }
  });
}

 @override
void dispose() {
  _videoRefreshTimer?.cancel();
  _controller?.dispose();
  super.dispose();
}
  
  // Add this method inside your _MVEState class
Future<void> saveVideoToGallery(String filePath, BuildContext context) async {
  try {
    final videoFile = File(filePath);
    if (!await videoFile.exists()) {
      throw Exception('Output file not found');
    }

    // Request storage permission
    final status = await Permission.storage.request();
    if (!status.isGranted) {
      throw Exception('Storage permission denied');
    }

    // Use image_gallery_saver_plus that's already in your dependencies
    final result = await ImageGallerySaverPlus.saveFile(filePath);

    if (result != null && result['isSuccess'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Video saved to gallery!')),
      );
    } else {
      throw Exception('Gallery save returned false');
    }
  } catch (e) {
    throw Exception('Gallery save failed: $e');
  }
}

  void _updateFrameTimes() {
    if (_controller == null || !_controller!.value.isInitialized) return;
    
    final duration = _controller!.value.duration;
    if (duration.inMilliseconds == 0) return;
    
    final fps = _controller!.value.size.width > 0 
      ? _controller!.value.size.width / _controller!.value.size.height * 30 
      : 30;
    
    frameDuration = 1 / fps;
    frameTimes = List.generate((duration.inSeconds * fps).ceil(), 
      (i) => i * frameDuration);
    
    if (isFrameByFrame) {
      final position = _controller!.value.position.inMilliseconds / 1000;
      currentFrame = frameTimes.indexWhere((t) => t >= position);
      if (currentFrame < 0) currentFrame = frameTimes.length - 1;
    }
  }

  Future pickVideo() async {
    final res = await FilePicker.platform.pickFiles(type: FileType.video);
    if (res?.files.single.path != null) {
      _videoPath = res!.files.single.path;
      _controller?.dispose();
      _controller = VideoPlayerController.file(File(_videoPath!))
        ..addListener(_updateFrameTimes)
        ..addListener(() => setState(() {}));
      await _controller!.initialize();
      _updateFrameTimes();
      setState(() {});
    }
  }

  void clearAll() {
    players.clear();
    drawings.clear();
    currentDrawing.clear();
    selectedPlayer = null;
    showPlayerControls = false;
    setState(() {});
  }

  void changeSpeed(double s) {
    playbackSpeed = s;
    _controller?.setPlaybackSpeed(s);
    setState(() {});
  }

  void addArrow2() {
  if (_controller == null || !_controller!.value.isInitialized) return;

  final now = _controller!.value.position.inSeconds.toDouble();

  // Find a position that doesn't overlap existing arrows or players, or just pick a default position
  Offset newPosition = Offset(150, 150);

  arrows.add(ArrowFigure(
    position: newPosition,
    startTime: now,
    endTime: _controller!.value.duration.inSeconds.toDouble(),
    size: 60,
    rotation: 0,
  ) as ArrowOverlay);

  setState(() {});
}

void addPlayer() {
  if (_controller == null || !_controller!.value.isInitialized) return;

  final now = _controller!.value.position.inSeconds.toDouble();

  // Try to find a non-overlapping position
  Offset newPosition = Offset(100.0, 100.0);
  double spacing = 60.0;
  bool positionFound = false;

  for (int row = 0; row < 10 && !positionFound; row++) {
    for (int col = 0; col < 10 && !positionFound; col++) {
      Offset candidate = Offset(100.0 + col * spacing, 100.0 + row * spacing);
      bool overlaps = players.any((p) => (p.position - candidate).distance < spacing - 10);

      if (!overlaps) {
        newPosition = candidate;
        positionFound = true;
      }
    }
  }

  final newPlayer = PlayerFigure(
    position: newPosition,
    startTime: now,
  endTime: _controller!.value.duration.inSeconds.toDouble(), 

    playerNumber: nextPlayerNumber++,
    jerseyColor: Colors.primaries[nextPlayerNumber % Colors.primaries.length],
  );

  setState(() {
    players.add(newPlayer);
    selectedPlayer = newPlayer;
    showPlayerControls = true;
  });
}



void addArrow() {
  final arrow = ArrowOverlay(
    start: Offset(100, 100),
    end: Offset(200, 150),
  );

  setState(() {
    arrows.add(arrow);
  });
}

  void toggleFrameByFrame() {
    isFrameByFrame = !isFrameByFrame;
    if (isFrameByFrame && _controller != null) {
      _controller!.pause();
    }
    setState(() {});
  }

  void goToNextFrame() {
    if (!isFrameByFrame || frameTimes.isEmpty) return;
    currentFrame = (currentFrame + 1) % frameTimes.length;
    _controller!.seekTo(Duration(seconds: frameTimes[currentFrame].toInt()));
    setState(() {});
  }

  void goToPrevFrame() {
    if (!isFrameByFrame || frameTimes.isEmpty) return;
    currentFrame = (currentFrame - 1) % frameTimes.length;
    _controller!.seekTo(Duration(seconds: frameTimes[currentFrame].toInt()));
    setState(() {});
  }

  void startDrawing(Offset position) {
    if (selectedPlayer != null) return;
    
    setState(() {
      isDrawing = true;
      currentDrawing = [position];
    });
  }

  void updateDrawing(Offset position) {
    if (!isDrawing) return;
    currentDrawing.add(position);
    setState(() {});
  }

  void endDrawing() {
    if (!isDrawing || currentDrawing.length < 2) {
      isDrawing = false;
      currentDrawing.clear();
      return;
    }
    
    final now = _controller?.value.position.inSeconds.toDouble() ?? 0;
    drawings.add(DrawingElement(
      points: List.from(currentDrawing),
      startTime: now,
    endTime: _controller!.value.duration.inSeconds.toDouble(), // Show until end of video
          createdAt: DateTime.now(),

          type: DrawingType.freehand, 

      color: currentDrawingColor,
      strokeWidth: currentStrokeWidth,
    ));
    
    isDrawing = false;
    currentDrawing.clear();
    setState(() {});
  }

    Future<void> exportVideo() async {
      if (_controller == null || _videoPath == null) return;

      final temp = await getTemporaryDirectory();
      final originalFile = File(_videoPath!);
      final originalDir = originalFile.parent.path;
      final outPath = '$originalDir/dalou_${DateTime.now().millisecondsSinceEpoch}.mp4';

      final overlaysDir = Directory('${temp.path}/overlays');
      if (await overlaysDir.exists()) {
        await overlaysDir.delete(recursive: true);
      }
      await overlaysDir.create();

      Map<int, List<int>> frameOverlays = {};

      // Process players
      for (var player in players) {
        final startFrame = (player.startTime / frameDuration).floor();
        final endFrame = (player.endTime / frameDuration).ceil();

        for (int frame = startFrame; frame <= endFrame; frame++) {
          if (frame >= 0 && frame < frameTimes.length) {
            final overlay = await _createPlayerOverlay(player, _controller!.value.size);
            frameOverlays[frame] = overlay;
          }
        }
      }

      for (var drawing in drawings) {
        final startFrame = (drawing.startTime / frameDuration).floor();
        final endFrame = (drawing.endTime / frameDuration).ceil();

        for (int frame = startFrame; frame <= endFrame; frame++) {
          if (frame >= 0 && frame < frameTimes.length) {
            final overlay = await _createDrawingOverlay(drawing, _controller!.value.size);
            if (frameOverlays.containsKey(frame)) {
              frameOverlays[frame] = overlay;
            } else {
              frameOverlays[frame] = overlay;
            }
          }
        }
      }

      for (var entry in frameOverlays.entries) {
        final path = '${overlaysDir.path}/overlay_${entry.key}.png';
        await File(path).writeAsBytes(entry.value);
      }

      String filterComplex = '';
      List<String> overlayInputs = [];
      int overlayCount = 0;

      var sortedFrames = frameOverlays.keys.toList()..sort();

      for (int frame in sortedFrames) {
        final time = frameTimes[frame];
        final path = '${overlaysDir.path}/overlay_$frame.png';
        overlayInputs.add('-i $path');

        if (overlayCount == 0) {
          filterComplex += '[0:v][1:v] overlay=enable=\'between(t,$time,${time + frameDuration})\' [tmp0]';
        } else {
          filterComplex += '; [tmp${overlayCount - 1}][${overlayCount + 1}:v] overlay=enable=\'between(t,$time,${time + frameDuration})\' [tmp$overlayCount]';
        }
        overlayCount++;
      }

      final inputs = ['-i', '$_videoPath', ...overlayInputs].join(' ');
      final mapOutput = overlayCount > 0 
        ? '-map [tmp${overlayCount - 1}] -map 0:a?'
        : '-map 0:v -map 0:a?';

      final cmd = overlayCount > 0
        ? '$inputs -filter_complex "$filterComplex" $mapOutput -c:a copy "$outPath"'
        : '$inputs -c copy "$outPath"';

      print("Executing command: $cmd");

      final session = await FFmpegKit.execute(cmd);
      final rc = await session.getReturnCode();

      if (rc != null && rc.isValueSuccess()) {
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Video saved successfully!"))
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Export failed. Error code: ${rc?.getValue()}"))
        );
      }
    }

  Future<List<int>> _createPlayerOverlay(PlayerFigure player, Size videoSize) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final size = player.size;
    final center = player.position;

    final textPainter = TextPainter(
      text: TextSpan(
        text: player.playerNumber.toString(),
        style: TextStyle(
          color: Colors.white,
          fontSize: size * 0.4,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas, 
      
      Offset(
        center.dx - textPainter.width / 2,
        center.dy - textPainter.height / 2,
      ),
    );

    if (player.isMoving && player.moveTarget != null) {
      final angle = atan2(
        player.moveTarget!.dy - center.dy,
        player.moveTarget!.dx - center.dx,
      );
      
      canvas.drawLine(
  center,
  Offset(
    center.dx + cos(angle) * size * 0.6,
    center.dy + sin(angle) * size * 0.6,
  ),
  Paint()..color = Colors.white,
);

    }

    final picture = recorder.endRecording();
    final image = await picture.toImage(
      videoSize.width.toInt(),
      videoSize.height.toInt(),
    );
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  

  Future<List<int>> _createDrawingOverlay(DrawingElement drawing, Size videoSize) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    final path = Path()..moveTo(drawing.points.first.dx, drawing.points.first.dy);
    for (final point in drawing.points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = drawing.color
        ..strokeWidth = drawing.strokeWidth
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    final picture = recorder.endRecording();
    final image = await picture.toImage(
      videoSize.width.toInt(),
      videoSize.height.toInt(),
    );
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }
Future<List<int>> _createArrowOverlay(
  Offset position,
  double size,
  Color color,
  Size videoSize,
) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);



  

  final paint = Paint()
    ..color = color
    ..strokeWidth = 3
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;




  final center = position;

  final path = Path();

  path.moveTo(center.dx - size / 2, center.dy);
  path.lineTo(center.dx + size / 2 * 0.7, center.dy);

  final arrowHeadSize = size * 0.3;
  path.moveTo(center.dx + size / 2 * 0.7, center.dy);
  path.lineTo(center.dx + size / 2 * 0.7 - arrowHeadSize, center.dy - arrowHeadSize);

  path.moveTo(center.dx + size / 2 * 0.7, center.dy);
  path.lineTo(center.dx + size / 2 * 0.7 - arrowHeadSize, center.dy + arrowHeadSize);

  canvas.drawPath(path, paint);

  canvas.drawCircle(center, size * 0.05, Paint()..color = color);

  final picture = recorder.endRecording();

  final image = await picture.toImage(
    videoSize.width.toInt(),
    videoSize.height.toInt(),
  );
  final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
  return byteData!.buffer.asUint8List();
}

  void _handlePlayerTap(PlayerFigure player) {
    setState(() {
      selectedPlayer = player;
      showPlayerControls = true;
    });
  }

  void _updatePlayerPosition(Offset newPosition) {
    if (selectedPlayer == null) return;
    
    setState(() {
      final index = players.indexOf(selectedPlayer!);
      players[index] = selectedPlayer!.copyWith(
        position: newPosition,
        isMoving: false,
        moveTarget: null,
      );
      selectedPlayer = players[index];
    });
  }

  void _setPlayerMovement(Offset target) {
    if (selectedPlayer == null) return;
    
    setState(() {
      final index = players.indexOf(selectedPlayer!);
      players[index] = selectedPlayer!.copyWith(
        isMoving: true,
        moveTarget: target,
        endTime: _controller?.value.position.inSeconds.toDouble() ?? selectedPlayer!.endTime,
      );
      selectedPlayer = players[index];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isFrameByFrame ? 'Frame-by-Frame Editor' : 'Video Editor'),
        actions: [
          IconButton(icon: Icon(Icons.upload_file), onPressed: pickVideo),
          IconButton(icon: Icon(Icons.clear), onPressed: clearAll),
          IconButton(icon: Icon(Icons.save), onPressed: exportVideo),
          IconButton(
            icon: Icon(isFrameByFrame ? Icons.video_settings : Icons.abc),
            onPressed: toggleFrameByFrame,
          ),
          IconButton(
  icon: Icon(
    _mode == EditorMode.draw ? Icons.edit : Icons.open_with,
    color: Colors.white,
  ),
  onPressed: () {
    setState(() {
      _mode = _mode == EditorMode.draw ? EditorMode.movePlayer : EditorMode.draw;
    });
  },
  tooltip: 'Toggle Draw/Move Mode',
),

        ],
      ),
      body: _controller == null || !_controller!.value.isInitialized
          ? Center(child: Text("No video selected"))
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
                      CustomPaint(
                        painter: DrawingPainter(
                              isVideoPaused: _controller != null && !_controller!.value.isPlaying, 
                          currentDrawing: currentDrawing,
                          drawings: drawings,
                          currentTime: _controller?.value.position.inSeconds.toDouble() ?? 0,
                          color: currentDrawingColor,
                          strokeWidth: currentStrokeWidth,
                        ),
                        size: Size.infinite,
                      ),
                      ...players.map((player) {
                        final bool isActive = (_controller?.value.position.inSeconds.toDouble() ?? 0) >= player.startTime &&
                            (_controller?.value.position.inSeconds.toDouble() ?? 0) <= player.endTime;
                        
                        if (!isActive) return Container();

                        final progress = ((_controller?.value.position.inSeconds.toDouble() ?? 0) - player.startTime) / 
                            (player.endTime - player.startTime);
                        
                          final currentPos = player.isMoving && player.moveTarget != null
                              ? Offset.lerp(player.position, player.moveTarget!, progress.clamp(0, 1))!
                              : player.position;

                        return Positioned(
                          left: currentPos.dx - player.size / 2,
                          top: currentPos.dy - player.size / 2,
                          child: GestureDetector(
                            // onTap: () => _handlePlayerTap(player),
                            // 
                        onPanUpdate: (details) {
  setState(() {
    final index = players.indexOf(player);
    if (index != -1) {
      players[index].position += details.delta;
    }
  });
},

child:
              
                               Center(
                                child: Image(image: AssetImage("assets/images/player1.png"),fit: BoxFit.fill,
                                color: Colors.black,
                                width: 90,height: 90,)
                                                               
                              ),
                          //  ),
                          ),
                        );
                      }).toList(),
                    ],
                  ),
                ),
                if (isFrameByFrame && frameTimes.isNotEmpty)
                  Positioned(
                    top: 20,
                    left: 20,
                    child: Container(
                      padding: EdgeInsets.all(8),
                      color: Colors.black54,
                      child: Text(
                        'Frame: $currentFrame/${frameTimes.length - 1}\n'
                        'Time: ${frameTimes[currentFrame].toStringAsFixed(2)}s',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    color: Colors.black54,
                    padding: EdgeInsets.all(8),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            IconButton(
                              icon: Icon(Icons.person_add, color: Colors.white),
                              onPressed: addPlayer,
                              tooltip: 'Add Player',
                            ),
                                      IconButton(icon: Icon(Icons.arrow_back), onPressed: addArrow),

                            ColorPickerButton(
                              currentColor: currentDrawingColor,
                              onColorChanged: (color) {
                                setState(() {
                                  currentDrawingColor = color;
                                });
                              },
                            ),
                            StrokeWidthSelector(
                              currentWidth: currentStrokeWidth,
                              onWidthChanged: (width) {
                                setState(() {
                                  currentStrokeWidth = width;
                                });
                              },
                            ),
                          ],
                        ),
                        if (showPlayerControls && selectedPlayer != null)
                          PlayerControls(
                            player: selectedPlayer!,
                            onDurationChanged: (duration) {
                              setState(() {
                                final index = players.indexOf(selectedPlayer!);
                                players[index] = selectedPlayer!.copyWith(
                                  endTime: selectedPlayer!.startTime + duration,
                                );
                                selectedPlayer = players[index];
                              });
                            },
                            onColorChanged: (color) {
                              setState(() {
                                final index = players.indexOf(selectedPlayer!);
                                players[index] = selectedPlayer!.copyWith(
                                  jerseyColor: color,
                                );
                                selectedPlayer = players[index];
                              });
                            },
                            onClose: () {
                              setState(() {
                                showPlayerControls = false;
                                selectedPlayer = null;
                              });
                            }, durations: null,
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
      bottomNavigationBar: _controller == null || !_controller!.value.isInitialized
          ? null
          : Container(
              color: Colors.black87,
              padding: EdgeInsets.all(8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround, 
                children: [
                  if (isFrameByFrame) ...[
                    IconButton(
                      icon: Icon(Icons.skip_previous, color: Colors.white),
                      onPressed: goToPrevFrame,
                    ),
                    IconButton(
                      icon: Icon(Icons.skip_next, color: Colors.white),
                      onPressed: goToNextFrame,
                    ),
                  ] else ...[
                    IconButton(
                      icon: Icon(
                        _controller!.value.isPlaying 
                          ? Icons.pause 
                          : Icons.play_arrow, 
                        color: Colors.white
                      ),
                      onPressed: () => setState(() {
                        _controller!.value.isPlaying 
                          ? _controller!.pause() 
                          : _controller!.play();
                      }),
                    ),
                  ],
                  DropdownButton<double>(
                    value: playbackSpeed,
                    dropdownColor: Colors.grey[800],
                    items: [0.25, 0.5, 0.75, 1.0, 1.5, 2.0].map((e) => 
                      DropdownMenuItem<double>(
                        value: e, 
                        child: Text("${e}x", style: TextStyle(color: Colors.white))
                      )
                    ).toList(),
                    onChanged: (v) => v != null ? changeSpeed(v) : null,
                  ),
                ]
              )
            ),
    );
  }
}

class DrawingPainter extends CustomPainter {
  final List<Offset> currentDrawing;
  final List<DrawingElement> drawings;
  final double currentTime;
  final Color color;
  final double strokeWidth;
    final bool isVideoPaused; // 👈 ADD THIS LINE

  

  DrawingPainter({
    required this.currentDrawing,
    required this.drawings,
    required this.currentTime,
    required this.color,
        required this.isVideoPaused, // 👈 AND THIS

    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Draw current active drawing
    if (currentDrawing.isNotEmpty) {
      final path = Path()..moveTo(currentDrawing.first.dx, currentDrawing.first.dy);
      for (final point in currentDrawing.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..strokeWidth = strokeWidth
          ..style= PaintingStyle.stroke
          ..strokeCap= StrokeCap.round,
      );
    }

    // Draw all saved drawings that are active at current time
  for (final drawing in drawings) {
  final shouldShow = currentTime >= drawing.startTime && currentTime <= drawing.endTime;

  // 👇 Show recently created drawings for 5 seconds if video is paused
  final isRecentlyDrawn = isVideoPaused &&
      DateTime.now().difference(drawing.createdAt).inSeconds < 5;

  if (shouldShow || isRecentlyDrawn) {
    final path = Path()..moveTo(drawing.points.first.dx, drawing.points.first.dy);
    for (final point in drawing.points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = drawing.color
        ..strokeWidth = drawing.strokeWidth
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
  }
}}


  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class ColorPickerButton extends StatelessWidget {
  final Color currentColor;
  final ValueChanged<Color> onColorChanged;

  const ColorPickerButton({
    required this.currentColor,
    required this.onColorChanged,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<Color>(
      icon: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: currentColor,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white),
        ),
      ),
      itemBuilder: (context) => [
        Colors.red,
        Colors.blue,
        Colors.green,
        Colors.yellow,
        Colors.orange,
        Colors.purple,
        Colors.white,
        Colors.black,
      ].map((color) => PopupMenuItem<Color>(
        value: color,
        child: Container(
          width: 24,
          height: 24,
          color: color,
        ),
      )).toList(),
      onSelected: onColorChanged,
    );
  }
}

class StrokeWidthSelector extends StatelessWidget {
  final double currentWidth;
  final ValueChanged<double> onWidthChanged;

  const StrokeWidthSelector({
    required this.currentWidth,
    required this.onWidthChanged,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<double>(
      icon: Icon(Icons.line_weight, color: Colors.white),
      itemBuilder: (context) => [1.0, 2.0, 3.0, 5.0, 8.0, 12.0].map((width) => 
        PopupMenuItem<double>(
          value: width,
          child: Text(width.toStringAsFixed(1)),
        )
      ).toList(),
      onSelected: onWidthChanged,
    );
  }
}

class PlayerControls extends StatelessWidget {
  final PlayerFigure player;
  final ValueChanged<double> onDurationChanged;
  final ValueChanged<Color> onColorChanged;
  final VoidCallback onClose;
  final durations ;

  const PlayerControls({
    required this.player,
    required this.onDurationChanged,
    required this.onColorChanged,
    required this.onClose,
    required this.durations,

  });

  @override
  Widget build(BuildContext context) {
    final durations = [1.0, 2.0, 5.0, 10.0, 30.0, 60.0];
    double currentDuration = player.endTime - player.startTime;

    double selectedDuration = durations.contains(currentDuration) ? currentDuration : 5.0;


    return Container(
      padding: EdgeInsets.all(8),
      margin: EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Player ${player.playerNumber}',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: Icon(Icons.close, color: Colors.white, size: 18),
                onPressed: onClose,
              ),
            ],
          ),
          SizedBox(height: 8),
          Row(
            children: [
              Text('Color:', style: TextStyle(color: Colors.white)),
              SizedBox(width: 8),
              ColorPickerButton(
                currentColor: player.jerseyColor,
                onColorChanged: onColorChanged,
              ),
            ],
          ),
          SizedBox(height: 8),
          Row(
            children: [
              
              Text('Duration:', style: TextStyle(color: Colors.white)),
              SizedBox(width: 8),
              DropdownButton<double>(
  value: selectedDuration,
                dropdownColor: Colors.grey[800],
                items: [1.0, 2.0, 5.0, 10.0, 30.0, 60.0].map((duration) => 
                  DropdownMenuItem<double>(
                    value: duration,
                    child: Text(
                      '${duration.toStringAsFixed(0)}s',
                      style: TextStyle(color: Colors.white),
                    ),
                  )
                ).toList(),
                onChanged: (value) {
                  if (value != null) onDurationChanged(value);
                },
              ),
              
            ],
          ),
        ],
      ),
    );
  }
}