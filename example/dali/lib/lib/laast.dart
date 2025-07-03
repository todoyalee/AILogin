
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:path_provider/path_provider.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:file_picker/file_picker.dart';
import 'package:saver_gallery/saver_gallery.dart';

class PlayerFigure {
  final Offset position;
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

  DrawingElement({
    required this.points,
    required this.startTime,
    required this.endTime,
    this.color = Colors.red,
    this.strokeWidth = 3.0,
  });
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
  double playbackSpeed = 1.0;
  bool isFrameByFrame = false;
  int currentFrame = 0;
  double frameDuration = 1 / 30;
  List<double> frameTimes = [];
  PlayerFigure? selectedPlayer;
  bool isDrawing = false;
  Color currentDrawingColor = Colors.red;
  double currentStrokeWidth = 3.0;
  int nextPlayerNumber = 1;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _updateFrameTimes() {
    if (_controller == null || !_controller!.value.isInitialized) return;

    final duration = _controller!.value.duration;
    if (duration.inMilliseconds == 0) return;

    const fps = 30.0; // Fixed FPS for simplicity
    frameDuration = 1 / fps;
    frameTimes = List.generate(
      (duration.inSeconds * fps).ceil(),
      (i) => i * frameDuration,
    );

    if (isFrameByFrame) {
      final position = _controller!.value.position.inMilliseconds / 1000;
      currentFrame = frameTimes.indexWhere((t) => t >= position);
      if (currentFrame < 0) currentFrame = frameTimes.length - 1;
    }
  }

  Future pickVideo() async {
    try {
      final res = await FilePicker.platform.pickFiles(type: FileType.video);
      if (res?.files.single.path != null) {
        _videoPath = res!.files.single.path;
        _controller?.dispose();
        _controller = VideoPlayerController.file(File(_videoPath!))
          ..addListener(_updateFrameTimes);
        await _controller!.initialize();
        _updateFrameTimes();
        setState(() {});
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking video: $e')),
      );
    }
  }

  void clearAll() {
    setState(() {
      players.clear();
      drawings.clear();
      currentDrawing.clear();
      selectedPlayer = null;
      isDrawing = false;
    });
  }

  void changeSpeed(double s) {
    setState(() {
      playbackSpeed = s;
      _controller?.setPlaybackSpeed(s);
    });
  }

  void addPlayer() {
    if (_controller == null || !_controller!.value.isInitialized) return;

    try {
      final now = _controller!.value.position.inSeconds.toDouble();
      final newPlayer = PlayerFigure(
        position: Offset(100 + (players.length * 60 % 200), 100),
        startTime: now,
        endTime: now + 5.0,
        playerNumber: nextPlayerNumber++,
        size: 40.0,
        jerseyColor: Colors.primaries[nextPlayerNumber % Colors.primaries.length],
      );

      setState(() {
        players.add(newPlayer);
        // Don't automatically select the new player
      });
    } catch (e) {
      debugPrint('Error adding player: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error adding player: $e')),
      );
    }
  }

  void toggleFrameByFrame() {
    setState(() {
      isFrameByFrame = !isFrameByFrame;
      if (isFrameByFrame && _controller != null) {
        _controller!.pause();
      }
    });
  }

  void goToNextFrame() {
    if (!isFrameByFrame || frameTimes.isEmpty) return;
    setState(() {
      currentFrame = (currentFrame + 1) % frameTimes.length;
      _controller!.seekTo(Duration(seconds: frameTimes[currentFrame].toInt()));
    });
  }

  void goToPrevFrame() {
    if (!isFrameByFrame || frameTimes.isEmpty) return;
    setState(() {
      currentFrame = (currentFrame - 1) % frameTimes.length;
      _controller!.seekTo(Duration(seconds: frameTimes[currentFrame].toInt()));
    });
  }

  void startDrawing(Offset position) {
    // Allow drawing even if players are present
    setState(() {
      isDrawing = true;
      currentDrawing = [position];
      selectedPlayer = null; // Deselect player to prioritize drawing
    });
  }

  void updateDrawing(Offset position) {
    if (!isDrawing) return;
    setState(() {
      currentDrawing.add(position);
    });
  }

  void endDrawing() {
    if (!isDrawing || currentDrawing.length < 2) {
      setState(() {
        isDrawing = false;
        currentDrawing.clear();
      });
      return;
    }

    final now = _controller?.value.position.inSeconds.toDouble() ?? 0;
    setState(() {
      drawings.add(DrawingElement(
        points: List.from(currentDrawing),
        startTime: now,
        endTime: now + 5.0,
        color: currentDrawingColor,
        strokeWidth: currentStrokeWidth,
      ));
      isDrawing = false;
      currentDrawing.clear();
    });
  }

  Future<List<int>> _createPlayerOverlay(PlayerFigure player, Size videoSize) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, videoSize.width, videoSize.height),
      Paint()..color = Colors.transparent,
    );

    final size = player.size;
    final center = player.position;

    canvas.drawCircle(
      center,
      size / 2,
      Paint()..color = player.jerseyColor.withOpacity(0.7),
    );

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
      canvas.drawCircle(
        Offset(
          center.dx + cos(angle) * size * 0.6,
          center.dy + sin(angle) * size * 0.6,
        ),
        size * 0.1,
        Paint()..color = Colors.white,
      );
    }

    final picture = recorder.endRecording();
    final image = await picture.toImage(videoSize.width.toInt(), videoSize.height.toInt());
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  Future<List<int>> _createDrawingOverlay(DrawingElement drawing, Size videoSize) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, videoSize.width, videoSize.height),
      Paint()..color = Colors.transparent,
    );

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
    final image = await picture.toImage(videoSize.width.toInt(), videoSize.height.toInt());
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  Future<List<int>> _combineOverlays(List<int> base, List<int> overlay, Size videoSize) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    final baseImage = ui.decodeImageFromList(Uint8List.fromList(base));
canvas.drawImage(baseImage, Offset.zero, Paint());

    final overlayImage =  ui.decodeImageFromList(Uint8List.fromList(overlay));
    canvas.drawImage(overlayImage, Offset.zero, Paint());

    final picture = recorder.endRecording();
    final image = await picture.toImage(videoSize.width.toInt(), videoSize.height.toInt());
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  Future<void> exportVideo() async {
    if (_controller == null || _videoPath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No video selected')),
      );
      return;
    }

    final tempDir = await getTemporaryDirectory();
    final originalFile = File(_videoPath!);
    final originalDir = originalFile.parent.path;
    final outPath = '$originalDir/edited_video_${DateTime.now().millisecondsSinceEpoch}.mp4';
    final overlaysDir = Directory('${tempDir.path}/overlays');

    if (await overlaysDir.exists()) {
      await overlaysDir.delete(recursive: true);
    }
    await overlaysDir.create();

    Map<int, List<int>> frameOverlays = {};
    final videoSize = _controller!.value.size;

    for (var player in players) {
      final startFrame = (player.startTime / frameDuration).floor();
      final endFrame = (player.endTime / frameDuration).ceil();
      for (int frame = startFrame; frame <= endFrame; frame++) {
        if (frame >= 0 && frame < frameTimes.length) {
          final overlay = await _createPlayerOverlay(player, videoSize);
          if (frameOverlays.containsKey(frame)) {
            frameOverlays[frame] = await _combineOverlays(frameOverlays[frame]!, overlay, videoSize);
          } else {
            frameOverlays[frame] = overlay;
          }
        }
      }
    }

    for (var drawing in drawings) {
      final startFrame = (drawing.startTime / frameDuration).floor();
      final endFrame = (drawing.endTime / frameDuration).ceil();
      for (int frame = startFrame; frame <= endFrame; frame++) {
        if (frame >= 0 && frame < frameTimes.length) {
          final overlay = await _createDrawingOverlay(drawing, videoSize);
          if (frameOverlays.containsKey(frame)) {
            frameOverlays[frame] = await _combineOverlays(frameOverlays[frame]!, overlay, videoSize);
          } else {
            frameOverlays[frame] = overlay;
          }
        }
      }
    }

    if (frameOverlays.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No edits to export')),
      );
      return;
    }

    final overlayFiles = <int, String>{};
    for (var entry in frameOverlays.entries) {
      final frame = entry.key;
      final path = '${overlaysDir.path}/overlay_${frame}.png';
      await File(path).writeAsBytes(entry.value);
      overlayFiles[frame] = path;
    }

    final fps = 1 / frameDuration;
    final inputs = overlayFiles.entries.map((e) => '-i "${e.value}"').join(' ');
    final filterComplex = overlayFiles.entries.asMap().entries.map((e) {
      final index = e.key + 1;
      final frame = e.value.key;
      final time = frame * frameDuration;
      return "[0:v][$index:v]overlay=0:0:enable='between(t,$time,${time + frameDuration})'[v$index];";
    }).join();
    final complexFilter = filterComplex.isNotEmpty ? "${filterComplex}[v${overlayFiles.length}]" : "[0:v]";

    final ffmpegCommand =
        '-i "$_videoPath" $inputs -filter_complex "$complexFilter" -c:v libx264 -pix_fmt yuv420p -r $fps -c:a copy "$outPath"';

    try {
      final session = await FFmpegKit.execute(ffmpegCommand);
      final returnCode = await session.getReturnCode();
      if (returnCode?.isValueSuccess() == true) {
        final result = await SaverGallery.saveFile(
          filePath: outPath,
          fileName: 'edited_video_${DateTime.now().millisecondsSinceEpoch}',
          skipIfExists: false,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.isSuccess
                ? 'Video exported and saved to gallery'
                : 'Failed to save video to gallery'),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Video export failed')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error during export: $e')),
      );
    } finally {
      if (await overlaysDir.exists()) {
        await overlaysDir.delete(recursive: true);
      }
    }
  }

  void _handlePlayerTap(PlayerFigure player) {
    setState(() {
      selectedPlayer = player;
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
        ],
      ),
      body: _controller == null || !_controller!.value.isInitialized
          ? Center(child: Text("No video selected"))
          : Stack(
              children: [
                GestureDetector(
                  onTapDown: (details) {
                    // Check if tapping on a player
                    final tapPos = details.localPosition;
                    PlayerFigure? tappedPlayer;
                    for (var player in players) {
                      final distance = (player.position - tapPos).distance;
                      if (distance < player.size / 2) {
                        tappedPlayer = player;
                        break;
                      }
                    }
                    setState(() {
                      selectedPlayer = tappedPlayer;
                      if (tappedPlayer != null) {
                        _setPlayerMovement(tapPos);
                      } else {
                        startDrawing(tapPos);
                      }
                    });
                  },
                  onPanStart: (details) {
                    if (selectedPlayer == null) {
                      startDrawing(details.localPosition);
                    }
                  },
                  onPanUpdate: (details) {
                    if (selectedPlayer != null) {
                      _updatePlayerPosition(details.localPosition);
                    } else if (isDrawing) {
                      updateDrawing(details.localPosition);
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
                          currentDrawing: currentDrawing,
                          drawings: drawings,
                          currentTime: _controller?.value.position.inSeconds.toDouble() ?? 0,
                          color: currentDrawingColor,
                          strokeWidth: currentStrokeWidth,
                        ),
                        size: Size.infinite,
                      ),
                      ...players.map((player) {
                        final isActive = (_controller?.value.position.inSeconds.toDouble() ?? 0) >=
                                player.startTime &&
                            (_controller?.value.position.inSeconds.toDouble() ?? 0) <= player.endTime;
                        if (!isActive) return Container();

                        final progress = ((_controller?.value.position.inSeconds.toDouble() ?? 0) -
                                player.startTime) /
                            (player.endTime - player.startTime);
                        final currentPos = player.isMoving && player.moveTarget != null
                            ? Offset.lerp(player.position, player.moveTarget!, progress.clamp(0, 1))!
                            : player.position;

                        return Positioned(
                          left: currentPos.dx - player.size / 2,
                          top: currentPos.dy - player.size / 2,
                          child: GestureDetector(
                            onTap: () => _handlePlayerTap(player),
                            onPanUpdate: (details) {
                              _updatePlayerPosition(Offset(
                                currentPos.dx + details.delta.dx,
                                currentPos.dy + details.delta.dy,
                              ));
                            },
                            child: Container(
                              width: player.size,
                              height: player.size,
                              decoration: BoxDecoration(
                                color: player.jerseyColor.withOpacity(0.7),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: selectedPlayer == player ? Colors.yellow : Colors.transparent,
                                  width: 3,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  player.playerNumber.toString(),
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: player.size * 0.4,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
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
                        if (selectedPlayer != null)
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
                        _controller!.value.isPlaying ? Icons.pause : Icons.play_arrow,
                        color: Colors.white,
                      ),
                      onPressed: () => setState(() {
                        _controller!.value.isPlaying ? _controller!.pause() : _controller!.play();
                      }),
                    ),
                  ],
                  DropdownButton<double>(
                    value: playbackSpeed,
                    dropdownColor: Colors.grey[800],
                    items: [0.25, 0.5, 0.75, 1.0, 1.5, 2.0].map((e) => DropdownMenuItem<double>(
                          value: e,
                          child: Text("${e}x", style: TextStyle(color: Colors.white)),
                        )).toList(),
                    onChanged: (v) => v != null ? changeSpeed(v) : null,
                  ),
                ],
              ),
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

  DrawingPainter({
    required this.currentDrawing,
    required this.drawings,
    required this.currentTime,
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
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
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );
    }

    for (final drawing in drawings) {
      if (currentTime >= drawing.startTime && currentTime <= drawing.endTime) {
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
    }
  }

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
      itemBuilder: (context) => [1.0, 2.0, 3.0, 5.0, 8.0, 12.0].map((width) => PopupMenuItem<double>(
            value: width,
            child: Text(width.toStringAsFixed(1)),
          )).toList(),
      onSelected: onWidthChanged,
    );
  }
}

class PlayerControls extends StatelessWidget {
  final PlayerFigure player;
  final ValueChanged<double> onDurationChanged;
  final ValueChanged<Color> onColorChanged;

  const PlayerControls({
    required this.player,
    required this.onDurationChanged,
    required this.onColorChanged,
  });

  @override
  Widget build(BuildContext context) {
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
          Text(
            'Player ${player.playerNumber}',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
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
                value: player.endTime - player.startTime,
                dropdownColor: Colors.grey[800],
                items: [1.0, 2.0, 5.0, 10.0, 30.0, 60.0].map((duration) => DropdownMenuItem<double>(
                      value: duration,
                      child: Text(
                        '${duration.toStringAsFixed(0)}s',
                        style: TextStyle(color: Colors.white),
                      ),
                    )).toList(),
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