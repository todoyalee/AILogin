import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:path_provider/path_provider.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:file_picker/file_picker.dart';
import 'package:saver_gallery/saver_gallery.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path/path.dart' as p;
import 'dart:math' as math;
import 'dart:convert';

// ... (FootballFeatureSelection, ColorPickerButton, StrokeWidthSelector, PlayerControls remain unchanged from previous artifact)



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
  final ValueChanged<String> onTypeChanged;
  final VoidCallback onClose;
  

  const PlayerControls({
    required this.player,
    required this.onDurationChanged,
    required this.onColorChanged,
    required this.onTypeChanged,
    required this.onClose,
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
        color: Colors.green[800]!.withOpacity(0.9),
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
              Text('Type:', style: TextStyle(color: Colors.white)),
              SizedBox(width: 8),
              DropdownButton<String>(
                value: player.playerType,
                dropdownColor: Colors.green[700],
                items: [
                  DropdownMenuItem(value: 'player', child: Text('Player', style: TextStyle(color: Colors.white))),
                  DropdownMenuItem(value: 'goalkeeper', child: Text('Goalkeeper', style: TextStyle(color: Colors.yellow))),
                  DropdownMenuItem(value: 'referee', child: Text('Referee', style: TextStyle(color: Colors.white))),
                ],
                onChanged: (value) {
                  if (value != null) onTypeChanged(value);
                },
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
                dropdownColor: Colors.green[700],
                items: durations.map((duration) => 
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
        Colors.white,
        Colors.yellow,
        Colors.red,
        Colors.blue,
        Colors.green,
        Colors.orange,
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

class PlayerFigure {
  final Offset position;
  final double startTime, endTime;
  final int playerNumber;
  final Color jerseyColor;
  final bool isMoving;
  final Offset? moveTarget;
  final double size;
  final String playerType;

  PlayerFigure({
    required this.position,
    required this.startTime,
    required this.endTime,
    required this.playerNumber,
    required this.jerseyColor,
    this.isMoving = false,
    this.moveTarget,
    this.size = 50.0,
    this.playerType = 'player',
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
    String? playerType,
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
      playerType: playerType ?? this.playerType,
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

class ArrowFigure {
  final Offset position;
  final double startTime, endTime;
  final double size;
  final double rotation;
  final Color color;

  ArrowFigure({
    required this.position,
    required this.startTime,
    required this.endTime,
    required this.size,
    required this.rotation,
    this.color = Colors.yellow,
  });
}

class Vlastt extends StatefulWidget {
  const Vlastt({Key? key}) : super(key: key);

  @override
  State createState() => _VlasttState();
}

class _VlasttState extends State<Vlastt> {
  VideoPlayerController? _controller;
  String? _videoPath;
  List<PlayerFigure> players = [];
  List<DrawingElement> drawings = [];
  List<ArrowFigure> arrows = [];
  List<Offset> currentDrawing = [];
  Offset? currentArrowStart;
  Offset? currentArrowEnd;
  double playbackSpeed = 1.0;
  bool isFrameByFrame = false;
  int currentFrame = 0;
  double frameDuration = 1 / 30;
  List<double> frameTimes = [];
  PlayerFigure? selectedPlayer;
  bool isDrawing = false;
  bool isDrawingArrow = false;
  Color currentDrawingColor = Colors.red;
  double currentStrokeWidth = 3.0;
  int nextPlayerNumber = 1;
  bool showPlayerControls = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> pickVideo() async {
    try {
      if (Platform.isAndroid) {
        if (!await Permission.manageExternalStorage.request().isGranted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Storage permission required to pick video')),
          );
          return;
        }
      } else if (Platform.isIOS) {
        if (!await Permission.photos.request().isGranted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Photo library permission required to pick video')),
          );
          return;
        }
      }

      final res = await FilePicker.platform.pickFiles(
        type: FileType.video,
        allowMultiple: false,
      );
      if (res == null || res.files.isEmpty || res.files.single.path == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No video selected')),
        );
        return;
      }

      final filePath = res.files.single.path!;
      if (!await File(filePath).exists()) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Selected video file is inaccessible')),
        );
        return;
      }

      _videoPath = filePath;
      _controller?.dispose();
      _controller = VideoPlayerController.file(File(_videoPath!))
        ..addListener(_updateFrameTimes)
        ..setLooping(false);
      await _controller!.initialize();
      _updateFrameTimes();
      setState(() {});
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking video: $e')),
      );
    }
  }

  void _updateFrameTimes() {
    if (_controller == null || !_controller!.value.isInitialized) return;

    final duration = _controller!.value.duration;
    if (duration.inMilliseconds == 0) return;

    const fps = 30.0;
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
    setState(() {});
  }

  void clearAll() {
    setState(() {
      players.clear();
      drawings.clear();
      arrows.clear();
      currentDrawing.clear();
      currentArrowStart = null;
      currentArrowEnd = null;
      selectedPlayer = null;
      nextPlayerNumber = 1;
      showPlayerControls = false;
    });
  }

  void changeSpeed(double s) {
    setState(() {
      playbackSpeed = s;
      _controller?.setPlaybackSpeed(s);
    });
  }

  void addPlayer({String playerType = 'player'}) {
    if (_controller == null || !_controller!.value.isInitialized) return;

    final now = _controller!.value.position.inSeconds.toDouble();
    Offset newPosition = Offset(100.0 + (players.length * 60 % 200), 100.0);

    final newPlayer = PlayerFigure(
      position: newPosition,
      startTime: now,
      endTime: _controller!.value.duration.inSeconds.toDouble(),
      playerNumber: nextPlayerNumber++,
      jerseyColor: playerType == 'goalkeeper'
          ? Colors.yellow
          : Colors.primaries[nextPlayerNumber % Colors.primaries.length],
      playerType: playerType,
    );

    setState(() {
      players.add(newPlayer);
      selectedPlayer = newPlayer;
      showPlayerControls = true;
    });
  }

  void addArrow() {
    if (_controller == null || !_controller!.value.isInitialized) return;

    final now = _controller!.value.position.inSeconds.toDouble();
    Offset newPosition = Offset(150, 150);

    arrows.add(ArrowFigure(
      position: newPosition,
      startTime: now,
      endTime: _controller!.value.duration.inSeconds.toDouble(),
      size: 60,
      rotation: 0,
      color: currentDrawingColor,
    ));

    setState(() {});
  }

  void startDrawing(Offset position) {
    setState(() {
      selectedPlayer = null;
      isDrawing = true;
      isDrawingArrow = false;
      currentArrowStart = null;
      currentArrowEnd = null;
      currentDrawing = [position];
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

  void startArrow(Offset position) {
    setState(() {
      selectedPlayer = null;
      isDrawing = false;
      isDrawingArrow = true;
      currentDrawing.clear();
      currentArrowStart = position;
      currentArrowEnd = position;
    });
  }

  void updateArrow(Offset position) {
    if (!isDrawingArrow) return;
    setState(() {
      currentArrowEnd = position;
    });
  }

  void endArrow() {
    if (!isDrawingArrow || currentArrowStart == null || currentArrowEnd == null) {
      setState(() {
        isDrawingArrow = false;
        currentArrowStart = null;
        currentArrowEnd = null;
      } );
      return;
    }

    final now = _controller?.value.position.inSeconds.toDouble() ?? 0;
    final dx = currentArrowEnd!.dx - currentArrowStart!.dx;
    final dy = currentArrowEnd!.dy - currentArrowStart!.dy;
    final size = math.sqrt(dx * dx + dy * dy);
    final rotation = math.atan2(dy, dx);

    setState(() {
      arrows.add(ArrowFigure(
        position: currentArrowStart! + Offset(dx / 2, dy / 2),
        startTime: now,
        endTime: now + 5.0,
        size: size.clamp(30.0, 100.0),
        rotation: rotation,
        color: currentDrawingColor,
      ));
      isDrawingArrow = false;
      currentArrowStart = null;
      currentArrowEnd = null;
    });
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

  Future<List<int>> _createCombinedOverlay(List<dynamic> elements, Size videoSize) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, videoSize.width, videoSize.height));

    canvas.drawColor(Colors.transparent, BlendMode.clear);

    for (final element in elements) {
      switch (element['type']) {
        case 'drawing':
          _drawDrawing3(canvas, element['drawing'] as DrawingElement, videoSize);
          break;
        case 'player':
          _drawPlayer(canvas, element['player'] as PlayerFigure, videoSize);
          break;
        case 'arrow':
          _drawArrow3(canvas, element['arrow'] as ArrowFigure, videoSize);
          break;
      }
    }

    final picture = recorder.endRecording();
    final image = await picture.toImage(videoSize.width.toInt(), videoSize.height.toInt());
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return byteData!.buffer.asUint8List();
  }

  void _drawPlayer(Canvas canvas, PlayerFigure player, ui.Size videoSize) {
    final center = player.position;
    final size = player.size;

    final paint = Paint()
      ..color = player.jerseyColor.withOpacity(1)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, size / 2, paint);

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
      final angle = math.atan2(
        player.moveTarget!.dy - center.dy,
        player.moveTarget!.dx - center.dx,
      );

      canvas.drawLine(
        center,
        Offset(
          center.dx + math.cos(angle) * size * 0.6,
          center.dy + math.sin(angle) * size * 0.6,
        ),
        Paint()
          ..color = Colors.white
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _drawDrawing3(Canvas canvas, DrawingElement drawing, Size videoSize) {
    if (drawing.points.isEmpty) return;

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

  void _drawArrow3(Canvas canvas, ArrowFigure arrow, Size videoSize) {
    final center = arrow.position;
    final size = arrow.size;
    final paint = Paint()
      ..color = arrow.color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(arrow.rotation);

    canvas.drawLine(
      Offset(-size / 2, 0),
      Offset(size / 2 * 0.7, 0),
      paint,
    );

    final arrowHeadSize = size * 0.3;
    final path = Path()
      ..moveTo(size / 2 * 0.7, 0)
      ..lineTo(size / 2 * 0.7 - arrowHeadSize, -arrowHeadSize)
      ..moveTo(size / 2 * 0.7, 0)
      ..lineTo(size / 2 * 0.7 - arrowHeadSize, arrowHeadSize);

    canvas.drawPath(path, paint);

    canvas.drawCircle(Offset.zero, size * 0.05, Paint()..color = arrow.color);

    canvas.restore();
  }

  Future<void> saveVideoToDownloads(BuildContext context) async {
    if (_videoPath == null || _controller == null || !_controller!.value.isInitialized) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('❌ No video loaded')),
      );
      return;
    }

    try {
      if (Platform.isAndroid) {
        if (!await Permission.manageExternalStorage.request().isGranted) {
          throw Exception('Storage permission not granted');
        }
      } else if (Platform.isIOS) {
        if (!await Permission.photos.request().isGranted) {
          throw Exception('Photo library permission not granted');
        }
      }

      Directory? outputDir;
      if (Platform.isAndroid) {
        outputDir = Directory('/storage/emulated/0/Download');
        if (!await outputDir.exists()) {
          await outputDir.create(recursive: true);
        }
      } else if (Platform.isIOS) {
        outputDir = await getApplicationDocumentsDirectory();
      }

      if (outputDir == null) {
        throw Exception('Could not access output directory');
      }

      final fileName = p.basename(_videoPath!);
      final outputPath = '${outputDir.path}/modified_$fileName';
      final tempDir = await getTemporaryDirectory();
      final tempDirPath = '${tempDir.path}/overlays_${DateTime.now().millisecondsSinceEpoch}';
      await Directory(tempDirPath).create(recursive: true);

      final videoDuration = _controller!.value.duration.inSeconds.toDouble();

      final timePoints = <double>{};
      for (final player in players) {
        timePoints.add(player.startTime);
        timePoints.add(player.endTime);
      }
      for (final drawing in drawings) {
        timePoints.add(drawing.startTime);
        timePoints.add(drawing.endTime);
      }
      for (final arrow in arrows) {
        timePoints.add(arrow.startTime);
        timePoints.add(arrow.endTime);
      }

      final sortedTimes = timePoints.where((t) => t >= 0 && t <= videoDuration).toList()..sort();
      if (sortedTimes.isEmpty) {
        await File(_videoPath!).copy(outputPath);
        if (await File(outputPath).exists()) {
            final result = await SaverGallery.saveFile(
                filePath: outputPath,
                fileName: 'modified_$fileName',
                skipIfExists: false,
            );
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result.isSuccess
                  ? '✅ Video saved to gallery'
                  : '❌ Failed to save video to gallery'),
            ),
          );
        } else {
          throw Exception('Output video file not found at: $outputPath');
        }
        return;
      }

      double fps = 30.0;
      try {
        final ffprobeSession = await FFmpegKit.execute(
            'ffprobe -v error -select_streams v:0 -show_entries stream=r_frame_rate -of json "$_videoPath"');
        final output = await ffprobeSession.getOutput();
        if (output != null && output.contains('r_frame_rate')) {
          final json = jsonDecode(output);
          final frameRateStr = json['streams'][0]['r_frame_rate'];
          final parts = frameRateStr.split('/');
          if (parts.length == 2) {
            fps = double.parse(parts[0]) / double.parse(parts[1]);
          }
        }
      } catch (e) {
        print('Failed to get frame rate: $e, defaulting to 30 FPS');
      }

      final overlayFiles = <String>[];
      final filterComplex = StringBuffer();
      final videoSize = Size(_controller!.value.size.width, _controller!.value.size.height);

      for (int i = 0; i < sortedTimes.length; i++) {
        final startTime = sortedTimes[i];
        final endTime = i < sortedTimes.length - 1 ? sortedTimes[i + 1] : videoDuration;

        final elements = [
          ...drawings
              .where((d) => d.startTime <= startTime && d.endTime >= startTime)
              .map((d) => {'type': 'drawing', 'drawing': d}),
          ...players
              .where((p) => p.startTime <= startTime && p.endTime >= startTime)
              .map((p) => {'type': 'player', 'player': p}),
          ...arrows
              .where((a) => a.startTime <= startTime && a.endTime >= startTime)
              .map((a) => {'type': 'arrow', 'arrow': a}),
        ];

        if (elements.isEmpty) continue;

        final overlayPath = '$tempDirPath/overlay_${i}_${DateTime.now().millisecondsSinceEpoch}.png';
        final overlayBytes = await _createCombinedOverlay(elements, videoSize);
        if (overlayBytes.isEmpty) {
          throw Exception('Failed to generate overlay for time $startTime');
        }
        await File(overlayPath).writeAsBytes(overlayBytes);
        if (!await File(overlayPath).exists()) {
          throw Exception('Overlay file not created at: $overlayPath');
        }
        overlayFiles.add(overlayPath);

        filterComplex.write('[0:v][${i + 1}:v]overlay=0:0:enable=\'between(t,$startTime,$endTime)\'[v${i + 1}];');
      }

      final command = [
        '-y',
        '-i', _videoPath!,
        ...overlayFiles.asMap().entries.expand((entry) => ['-i', entry.value]),
        '-filter_complex', filterComplex.isNotEmpty ? '${filterComplex}[v${overlayFiles.length}]' : '[0:v]',
        '-map', filterComplex.isNotEmpty ? '[v${overlayFiles.length}]' : '[0:v]',
        '-map', '0:a?',
        '-c:v', 'libx264',
        '-pix_fmt', 'yuv420p',
        '-r', fps.toString(),
        '-c:a', 'copy',
        outputPath,
      ];

      print('📽️ FFmpeg Command: ${command.join(' ')}');

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      final session = await FFmpegKit.executeWithArguments(command);
      final logs = await session.getAllLogsAsString();
      print('🔍 FFmpeg Logs:\n$logs');

      final returnCode = await session.getReturnCode();

      for (final overlayPath in overlayFiles) {
        await File(overlayPath).delete();
      }
      if (await Directory(tempDirPath).exists()) {
        await Directory(tempDirPath).delete(recursive: true);
      }

      Navigator.pop(context);

      if (returnCode != null && ReturnCode.isSuccess(returnCode)) {
        if (await File(outputPath).exists()) {
          final result = await SaverGallery.saveFile(
            fileName: outputPath,
            filePath: 'modified_$fileName',
            skipIfExists: false,
          );
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result.isSuccess
                  ? '✅ Modified video saved to gallery'
                  : '❌ Failed to save video to gallery'),
            ),
          );
        } else {
          throw Exception('Output video file not found at: $outputPath');
        }
      } else {
        throw Exception('FFmpeg failed: $logs');
      }
    } catch (e) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Failed to download modified video: ${e.toString()}')),
      );
    }
  }

  void _handlePlayerTap(PlayerFigure player, Offset tapPosition) {
    setState(() {
      selectedPlayer = player;
      isDrawing = false;
      isDrawingArrow = false;
      currentDrawing.clear();
      currentArrowStart = null;
      currentArrowEnd = null;
      showPlayerControls = true;
    });
  }

  void _updatePlayerPosition(PlayerFigure player, Offset newPosition) {
    setState(() {
      final index = players.indexOf(player);
      if (index != -1) {
        players[index] = player.copyWith(
          position: newPosition,
          isMoving: false,
          moveTarget: null,
        );
        if (selectedPlayer == player) {
          selectedPlayer = players[index];
        }
      }
    });
  }

  void _setPlayerMovement(PlayerFigure player, Offset target) {
    setState(() {
      final index = players.indexOf(player);
      if (index != -1) {
        players[index] = player.copyWith(
          isMoving: true,
          moveTarget: target,
          endTime: _controller?.value.position.inSeconds.toDouble() ?? player.endTime,
        );
        if (selectedPlayer == player) {
          selectedPlayer = players[index];
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isFrameByFrame ? 'Frame-by-Frame Editor' : 'Video Editor'),
        actions: [
          IconButton(icon: const Icon(Icons.upload_file), onPressed: pickVideo),
          IconButton(icon: const Icon(Icons.clear), onPressed: clearAll),
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: () => saveVideoToDownloads(context),
          ),
          IconButton(
            icon: Icon(isFrameByFrame ? Icons.video_settings : Icons.abc),
            onPressed: toggleFrameByFrame,
          ),
          IconButton(
            icon: const Icon(Icons.arrow_forward),
            onPressed: addArrow,
            tooltip: 'Add Arrow',
          ),
        ],
      ),
      body: _controller == null || !_controller!.value.isInitialized
          ? const Center(child: Text("No video selected"))
          : Stack(
              children: [
                GestureDetector(
                  onPanStart: (details) {
                    bool playerTapped = false;
                    for (var player in players) {
                      final distance = (player.position - details.localPosition).distance;
                      if (distance < player.size / 2) {
                        _handlePlayerTap(player, details.localPosition);
                        playerTapped = true;
                        break;
                      }
                    }
                    if (!playerTapped) {
                      if (isDrawingArrow) {
                        startArrow(details.localPosition);
                      } else {
                        startDrawing(details.localPosition);
                      }
                    }
                  },
                  onPanUpdate: (details) {
                    if (isDrawing) {
                      updateDrawing(details.localPosition);
                    } else if (isDrawingArrow) {
                      updateArrow(details.localPosition);
                    } else if (selectedPlayer != null) {
                      _updatePlayerPosition(
                        selectedPlayer!,
                        Offset(
                          selectedPlayer!.position.dx + details.delta.dx,
                          selectedPlayer!.position.dy + details.delta.dy,
                        ),
                      );
                    }
                  },
                  onPanEnd: (details) {
                    if (isDrawing) {
                      endDrawing();
                    } else if (isDrawingArrow) {
                      endArrow();
                    }
                  },
                  onTapDown: (details) {
                    bool playerTapped = false;
                    for (var player in players) {
                      final distance = (player.position - details.localPosition).distance;
                      if (distance < player.size / 2) {
                        _handlePlayerTap(player, details.localPosition);
                        _setPlayerMovement(player, details.localPosition);
                        playerTapped = true;
                        break;
                      }
                    }
                    if (!playerTapped) {
                      setState(() {
                        selectedPlayer = null;
                        isDrawing = false;
                        isDrawingArrow = false;
                        currentDrawing.clear();
                        currentArrowStart = null;
                        currentArrowEnd = null;
                        showPlayerControls = false;
                      });
                    }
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
                          arrows: arrows,
                          currentArrowStart: currentArrowStart,
                          currentArrowEnd: currentArrowEnd,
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
                        if (!isActive) return const SizedBox.shrink();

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
                            onTap: () => _handlePlayerTap(player, currentPos),
                            onPanUpdate: (details) {
                              _updatePlayerPosition(
                                player,
                                Offset(
                                  currentPos.dx + details.delta.dx,
                                  currentPos.dy + details.delta.dy,
                                ),
                              );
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
                      padding: const EdgeInsets.all(8),
                      color: Colors.black54,
                      child: Text(
                        'Frame: $currentFrame/${frameTimes.length - 1}\n'
                        'Time: ${frameTimes[currentFrame].toStringAsFixed(2)}s',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    color: Colors.black54,
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.person_add, color: Colors.white),
                              onPressed: () => addPlayer(),
                              tooltip: 'Add Player',
                            ),
                            IconButton(
                              icon: const Icon(Icons.sports_soccer, color: Colors.white),
                              onPressed: () => addPlayer(playerType: 'goalkeeper'),
                              tooltip: 'Add Goalkeeper',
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
                        if (selectedPlayer != null && showPlayerControls)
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
                            }, onTypeChanged: (String value) {  }, onClose: () {  },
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
              padding: const EdgeInsets.all(8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  if (isFrameByFrame) ...[
                    IconButton(
                      icon: const Icon(Icons.skip_previous, color: Colors.white),
                      onPressed: goToPrevFrame,
                    ),
                    IconButton(
                      icon: const Icon(Icons.skip_next, color: Colors.white),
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
                          child: Text("${e}x", style: const TextStyle(color: Colors.white)),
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
  final List<ArrowFigure> arrows;
  final Offset? currentArrowStart;
  final Offset? currentArrowEnd;
  final double currentTime;
  final Color color;
  final double strokeWidth;

  DrawingPainter({
    required this.currentDrawing,
    required this.drawings,
    required this.arrows,
    this.currentArrowStart,
    this.currentArrowEnd,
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

    if (currentArrowStart != null && currentArrowEnd != null) {
      final paint = Paint()
        ..color = color
        ..strokeWidth = strokeWidth
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      canvas.drawLine(currentArrowStart!, currentArrowEnd!, paint);

      final angle = math.atan2(
        currentArrowEnd!.dy - currentArrowStart!.dy,
        currentArrowEnd!.dx - currentArrowStart!.dx,
      );
      const arrowHeadSize = 10.0;
      final p1 = currentArrowEnd! +
          Offset(math.cos(angle + math.pi / 6) * arrowHeadSize, math.sin(angle + math.pi / 6) * arrowHeadSize);
      final p2 = currentArrowEnd! +
          Offset(math.cos(angle - math.pi / 6) * arrowHeadSize, math.sin(angle - math.pi / 6) * arrowHeadSize);
      canvas.drawLine(currentArrowEnd!, p1, paint);
      canvas.drawLine(currentArrowEnd!, p2, paint);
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

    for (final arrow in arrows) {
      if (currentTime >= arrow.startTime && currentTime <= arrow.endTime) {
        final center = arrow.position;
        final size = arrow.size;
        final paint = Paint()
          ..color = arrow.color
          ..strokeWidth = 3
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;

        canvas.save();
        canvas.translate(center.dx, center.dy);
        canvas.rotate(arrow.rotation);

        canvas.drawLine(
          Offset(-size / 2, 0),
          Offset(size / 2 * 0.7, 0),
          paint,
        );

        final arrowHeadSize = size * 0.3;
        final path = Path()
          ..moveTo(size / 2 * 0.7, 0)
          ..lineTo(size / 2 * 0.7 - arrowHeadSize, -arrowHeadSize)
          ..moveTo(size / 2 * 0.7, 0)
          ..lineTo(size / 2 * 0.7 - arrowHeadSize, arrowHeadSize);

        canvas.drawPath(path, paint);

        canvas.drawCircle(Offset.zero, size * 0.05, Paint()..color = arrow.color);

        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}