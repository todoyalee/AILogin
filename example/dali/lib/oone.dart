import 'dart:async';
import 'dart:ui' as ui;
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:path_provider/path_provider.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:file_picker/file_picker.dart';
import 'package:saver_gallery/saver_gallery.dart';
import 'dart:math' as math;

enum EditorMode { draw, movePlayer, idle }
enum DrawingType { freehand, arrow }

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
  final String playerType; // 'player', 'goalkeeper', 'referee'

  PlayerFigure({
    required this.position,
    required this.startTime,
    required this.endTime,
    required this.playerNumber,
    this.jerseyColor = Colors.blue,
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
  final DrawingType type;
  final DateTime createdAt;

  DrawingElement({
    required this.points,
    required this.startTime,
    required this.endTime,
    this.color = Colors.white,
    this.strokeWidth = 3.0,
    required this.type,
    required this.createdAt,
  });
}

class MVE extends StatefulWidget {
  @override
  State createState() => _MVEState();
}

class _MVEState extends State<MVE> {
  VideoPlayerController? _controller;
  String? _videoPath;
  List<PlayerFigure> players = [];
  List<DrawingElement> drawings = [];
  List<Offset> currentDrawing = [];
  List<ArrowFigure> arrows = [];
  double playbackSpeed = 1.0;
  bool isFrameByFrame = false;
  int currentFrame = 0;
  double frameDuration = 1/30;
  List<double> frameTimes = [];
  PlayerFigure? selectedPlayer;
  bool isDrawing = false;
  Color currentDrawingColor = Colors.white;
  double currentStrokeWidth = 3.0;
  int nextPlayerNumber = 1;
  bool showPlayerControls = false;
  Timer? _videoRefreshTimer;
  EditorMode _mode = EditorMode.idle;
  bool _showFieldGrid = true;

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

  void _updateFrameTimes() {
    if (_controller == null || !_controller!.value.isInitialized) return;
    
    final duration = _controller!.value.duration;
    if (duration.inMilliseconds == 0) return;
    
    final fps = 30; // Assume 30 FPS for simplicity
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
    arrows.clear();
    selectedPlayer = null;
    showPlayerControls = false;
    setState(() {});
  }

  void changeSpeed(double s) {
    playbackSpeed = s;
    _controller?.setPlaybackSpeed(s);
    setState(() {});
  }

  void addPlayer({String playerType = 'player'}) {
    if (_controller == null || !_controller!.value.isInitialized) return;

    final now = _controller!.value.position.inSeconds.toDouble();
    Offset newPosition = Offset(100.0, 100.0);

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
    ));

    setState(() {});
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
      endTime: _controller!.value.duration.inSeconds.toDouble(),
      type: DrawingType.freehand,
      createdAt: DateTime.now(),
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
final path = '${overlaysDir.path}/overlay_${frame + 1}.png';  // Start from 1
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
          print("Video saved to: $outPath");

      await SaverGallery.saveFile(
        filePath: outPath, 
        fileName: 'dali.mp4', 
        skipIfExists: true
      );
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
  Future<void> exportVideo2() async {
  if (_controller == null || _videoPath == null) return;

  final temp = await getTemporaryDirectory();
  final originalFile = File(_videoPath!);
  final originalDir = originalFile.parent.path;
  final outPath = '$originalDir/daloueeee_${DateTime.now().millisecondsSinceEpoch}.mp4';

  final overlaysDir = Directory('${temp.path}/overlays');
  if (await overlaysDir.exists()) await overlaysDir.delete(recursive: true);
  await overlaysDir.create();

  // 1. Create a map to store ALL elements per frame
  final frameElements = <int, List<dynamic>>{};

  // 2. Process players with interpolation
  for (final player in players) {
    final startFrame = (player.startTime / frameDuration).floor();
    final endFrame = (player.endTime / frameDuration).ceil();

    for (int frame = startFrame; frame <= endFrame; frame++) {
      if (frame < 0 || frame >= frameTimes.length) continue;
      
      // Calculate interpolated position
      final frameTime = frameTimes[frame];
      final progress = ((frameTime - player.startTime) / 
          (player.endTime - player.startTime)).clamp(0, 1);
      
      final position = player.isMoving && player.moveTarget != null
          ? Offset.lerp(player.position, player.moveTarget!, progress.toDouble())!
          : player.position;

      frameElements.putIfAbsent(frame, () => []).add({
        'type': 'player',
        'player': player.copyWith(position: position),
      });
    }
  }

  // 3. Process drawings
  for (final drawing in drawings) {
    final startFrame = (drawing.startTime / frameDuration).floor();
    final endFrame = (drawing.endTime / frameDuration).ceil();

    for (int frame = startFrame; frame <= endFrame; frame++) {
      if (frame < 0 || frame >= frameTimes.length) continue;
      frameElements.putIfAbsent(frame, () => []).add({
        'type': 'drawing',
        'drawing': drawing,
      });
    }
  }

  // 4. Process arrows
  for (final arrow in arrows) {
    final startFrame = (arrow.startTime / frameDuration).floor();
    final endFrame = (arrow.endTime / frameDuration).ceil();

    for (int frame = startFrame; frame <= endFrame; frame++) {
      if (frame < 0 || frame >= frameTimes.length) continue;
      frameElements.putIfAbsent(frame, () => []).add({
        'type': 'arrow',
        'arrow': arrow,
      });
    }
  }

  // 5. Generate combined overlays per frame
  for (final entry in frameElements.entries) {
    final frame = entry.key;
    final elements = entry.value;
    final overlayBytes = await _createCombinedOverlay(
      elements,
      _controller!.value.size,
    );
    final path = '${overlaysDir.path}/overlay_$frame.png';
    await File(path).writeAsBytes(overlayBytes);
  }

  // 6. Build efficient FFmpeg command - FIXED FILTERGRAPH
  final hasOverlays = frameElements.isNotEmpty;
  List<String> cmdParts = [
    '-i',
    _videoPath!,
  ];

  String filterComplex = '';
  
  if (hasOverlays) {
    // Add all overlay inputs
    for (int i = 0; i < frameElements.length; i++) {
      final frame = frameElements.keys.elementAt(i);
      cmdParts.add('-i');
      cmdParts.add('${overlaysDir.path}/overlay_$frame.png');
    }

    // Build filtergraph
    filterComplex = '[0:v]';
    for (int i = 0; i < frameElements.length; i++) {
      final frame = frameElements.keys.elementAt(i);
      final time = frameTimes[frame];
      final duration = frameDuration;
      
      filterComplex +=
          '[$i+1:v] overlay=enable=\'between(t,$time,${time + duration})\' [v${i}]; [v${i}]';
    }
    
    // Remove last [vX] and complete chain
    filterComplex = filterComplex.substring(0, filterComplex.length - 6);
  }

  // 7. Construct final command
  List<String> fullCommand = [
    ...cmdParts,
    if (hasOverlays) ...['-filter_complex', filterComplex],
    if (hasOverlays) '-map', 
    if (hasOverlays) '[v0]',  // Use the final video stream
    if (!hasOverlays) ...['-c:v', 'copy'], // No overlays, just copy
    '-map', '0:a?',          // Audio
    '-c:a', 'copy',
    '-y',
    outPath
  ];

  // Print executable command
  final cmd = fullCommand.map((arg) => arg.contains(' ') ? '"$arg"' : arg).join(' ');
  print("Executing command: ffmpeg $cmd");

  final session = await FFmpegKit.execute(cmd);
  final rc = await session.getReturnCode();

  // Get detailed logs
  final logs = await session.getAllLogsAsString();
  print("FFmpeg Logs: $logs");

  if (rc != null && rc.isValueSuccess()) {
    await SaverGallery.saveFile(
      filePath: outPath, 
      fileName: 'edit.mp4', 
      skipIfExists: true
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Video saved successfully!"))
    );
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Export failed. Error: ${rc?.getValue()}\n${logs?.substring(0, 200)}"))
    );
  }
}

// FIXED: Ensure we fill the background with transparency
Future<List<int>> _createCombinedOverlay(
  List<dynamic> elements, 
  Size videoSize
) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, videoSize.width, videoSize.height));
  
  // Fill with transparent background
  canvas.drawColor(Colors.transparent, BlendMode.clear);
  
  // Draw in correct order
  for (final element in elements) {
    switch (element['type']) {
      case 'drawing':
        _drawDrawing3(canvas, element['drawing'] as DrawingElement , videoSize);
        break;
      case 'player':
        _drawPlayer3(canvas, element['player'] as PlayerFigure, videoSize);
        break;
      case 'arrow':
        _drawArrow3(canvas, element['arrow'] as ArrowFigure, videoSize);
        break;
    }
  }

  final picture = recorder.endRecording();
  final image = await picture.toImage(
    videoSize.width.toInt(),
    videoSize.height.toInt(),
  );
  final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose(); // Prevent memory leaks
  return byteData!.buffer.asUint8List();
}

// FIXED: Ensure drawings are visible
void _drawDrawing(Canvas canvas, DrawingElement drawing, ui.Size videoSize) {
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
      ..strokeCap = StrokeCap.round
      ..blendMode = BlendMode.srcOver, // Ensure visible
  );
}

// FIXED: Make player visible with opaque color
void _drawPlayer(Canvas canvas, PlayerFigure player, ui.Size videoSize) {
  final center = player.position;
  final size = player.size;

  // Use solid color instead of transparency
  final paint = Paint()
    ..color = player.jerseyColor.withOpacity(1) // FULL OPAQUE
    ..style = PaintingStyle.fill;

  canvas.drawCircle(center, size / 2, paint);
  
  // Draw player number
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

  // Draw movement line if needed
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
      Paint()
        ..color = Colors.white
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
  }
}

// FIXED: Make arrows visible
void _drawArrow(Canvas canvas, ArrowFigure arrow, ui.Size videoSize) {
  final center = arrow.position;
  final size = arrow.size;
  final paint = Paint()
    ..color = Colors.yellow.withOpacity(1) // FULL OPAQUE
    ..strokeWidth = 3
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.rotate(arrow.rotation);

  // Draw arrow shaft
  canvas.drawLine(
    Offset(-size / 2, 0),
    Offset(size / 2 * 0.7, 0),
    paint,
  );

  // Draw arrowhead
  final arrowHeadSize = size * 0.3;
  final path = Path()
    ..moveTo(size / 2 * 0.7, 0)
    ..lineTo(size / 2 * 0.7 - arrowHeadSize, -arrowHeadSize)
    ..moveTo(size / 2 * 0.7, 0)
    ..lineTo(size / 2 * 0.7 - arrowHeadSize, arrowHeadSize);

  canvas.drawPath(path, paint);

  // Draw pivot circle
  canvas.drawCircle(Offset.zero, size * 0.05, 
    Paint()..color = Colors.yellow.withOpacity(1) // FULL OPAQUE
  );
  
  canvas.restore();
}

Future<void> exportVideo3() async {
  print("Exporting video with overlays...");
  if (_controller == null || _videoPath == null) return;

  final temp = await getTemporaryDirectory();
  final originalFile = File(_videoPath!);
  final originalDir = originalFile.parent.path;
  final outPath = '$originalDir/daloueeee_${DateTime.now().millisecondsSinceEpoch}.mp4';

  final overlaysDir = Directory('${temp.path}/overlays');
  if (await overlaysDir.exists()) await overlaysDir.delete(recursive: true);
  await overlaysDir.create();

  // 1. Create a map to store ALL elements per frame
  final frameElements = <int, List<dynamic>>{};

  // 2. Process players with interpolation
  for (final player in players) {
    final startFrame = (player.startTime / frameDuration).floor();
    final endFrame = (player.endTime / frameDuration).ceil();

    for (int frame = startFrame; frame <= endFrame; frame++) {
      if (frame < 0 || frame >= frameTimes.length) continue;
      
      // Calculate interpolated position
      final frameTime = frameTimes[frame];
      final progress = ((frameTime - player.startTime) / 
          (player.endTime - player.startTime)).clamp(0, 1);
      
      final position = player.isMoving && player.moveTarget != null
          ? Offset.lerp(player.position, player.moveTarget!, progress.toDouble())!
          : player.position;

      frameElements.putIfAbsent(frame, () => []).add({
        'type': 'player',
        'player': player.copyWith(position: position),
      });
    }
  }

  // 3. Process drawings
  for (final drawing in drawings) {
    final startFrame = (drawing.startTime / frameDuration).floor();
    final endFrame = (drawing.endTime / frameDuration).ceil();

    for (int frame = startFrame; frame <= endFrame; frame++) {
      if (frame < 0 || frame >= frameTimes.length) continue;
      frameElements.putIfAbsent(frame, () => []).add({
        'type': 'drawing',
        'drawing': drawing,
      });
    }
  }

  // 4. Process arrows
  for (final arrow in arrows) {
    final startFrame = (arrow.startTime / frameDuration).floor();
    final endFrame = (arrow.endTime / frameDuration).ceil();

    for (int frame = startFrame; frame <= endFrame; frame++) {
      if (frame < 0 || frame >= frameTimes.length) continue;
      frameElements.putIfAbsent(frame, () => []).add({
        'type': 'arrow',
        'arrow': arrow,
      });
    }
  }

  // 5. Generate combined overlays per frame
  for (final entry in frameElements.entries) {
    final frame = entry.key;
    final elements = entry.value;
    final overlayBytes = await _createCombinedOverlay3(
      elements,
      _controller!.value.size,
    );
    final path = '${overlaysDir.path}/overlay_$frame.png';
    await File(path).writeAsBytes(overlayBytes);
  }

  // 6. Build efficient FFmpeg command
  final hasOverlays = frameElements.isNotEmpty;
  final inputs = ['-i', _videoPath!];
  final overlayInputs = [];
  final filters = [];

  if (hasOverlays) {
    for (int i = 0; i < frameElements.length; i++) {
      final frame = frameElements.keys.elementAt(i);
      final time = frameTimes[frame];
      final path = '${overlaysDir.path}/overlay_$frame.png';
      overlayInputs.add('-i');
      overlayInputs.add(path);
      
      // Add overlay for this frame with exact timing
      filters.add(
        "[0:v][${i + 1}:v] overlay=enable='between(t,$time,${time + frameDuration})'"
      );
      
      if (i < frameElements.length - 1) {
        filters.add("[tmp$i]; [tmp$i]");
      }
    }
  }

  // 7. Construct final command
  final filterComplex = filters.join(' ');
  final allInputs = [...inputs, ...overlayInputs];
  final mapOutput = hasOverlays 
      ? '-map [${"tmp${frameElements.length - 1}"}] -map 0:a?'
      : '-map 0:v -map 0:a?';

  // Build FFmpeg command
final cmd = [
    '-framerate', '${1/frameDuration}',  // Add this
  '-i', _videoPath!,
  if (hasOverlays) ...['-i', '${overlaysDir.path}/overlay_%d.png'],
  if (hasOverlays) '-filter_complex',
  if (hasOverlays) 
    '[0:v][1:v] overlay=eof_action=pass:shortest=1,format=yuv420p[outv]',
  if (hasOverlays) '-map', '[outv]',
  if (!hasOverlays) '-map', '0:v',
  '-map', '0:a?',
  '-c:a', 'copy',
  '-y', outPath
].join(' ');

  print("Executing command: $cmd");

  final session = await FFmpegKit.execute(cmd);
  final rc = await session.getReturnCode();

  if (rc != null && rc.isValueSuccess()) {
    await SaverGallery.saveFile(
      filePath: outPath, 
      fileName: 'edit.mp4', 
      skipIfExists: true
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Video saved successfully!"))
    );
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Export failed. Error code: ${rc?.getValue()}"))
    );
  }
}

// 8. Combined overlay generator
Future<List<int>> _createCombinedOverlay3(
  List<dynamic> elements, 
  Size videoSize
) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, videoSize.width, videoSize.height));
  
  // Draw in correct order: drawings -> players -> arrows
  for (final element in elements) {
    switch (element['type']) {
      case 'drawing':
        _drawDrawing3(canvas, element['drawing'] as DrawingElement, videoSize);
        break;
      case 'player':
        _drawPlayer3(canvas, element['player'] as PlayerFigure, videoSize);
        break;
      case 'arrow':
        _drawArrow3(canvas, element['arrow'] as ArrowFigure, videoSize);
        break;
    }
  }

  final picture = recorder.endRecording();
  final image = await picture.toImage(
    videoSize.width.toInt(),
    videoSize.height.toInt(),
  );
  final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
  return byteData!.buffer.asUint8List();
}

// 9. Fixed drawing methods
void _drawPlayer3(Canvas canvas, PlayerFigure player, Size videoSize) {
  final center = player.position;
  final size = player.size;

  // Draw player body
  final paint = Paint()..color = player.jerseyColor;
  canvas.drawCircle(center, size / 2, paint);
  
  // Draw player number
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

  // Draw movement direction if needed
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
    ..color = Colors.yellow
    ..strokeWidth = 3
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.rotate(arrow.rotation);

  // Draw arrow shaft
  canvas.drawLine(
    Offset(-size / 2, 0),
    Offset(size / 2 * 0.7, 0),
    paint,
  );

  // Draw arrowhead
  final arrowHeadSize = size * 0.3;
  final path = Path()
    ..moveTo(size / 2 * 0.7, 0)
    ..lineTo(size / 2 * 0.7 - arrowHeadSize, -arrowHeadSize)
    ..moveTo(size / 2 * 0.7, 0)
    ..lineTo(size / 2 * 0.7 - arrowHeadSize, arrowHeadSize);

  canvas.drawPath(path, paint);

  // Draw pivot circle
  canvas.drawCircle(Offset.zero, size * 0.05, Paint()..color = Colors.yellow);
  
  canvas.restore();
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


  Widget _buildPlayerIcon(PlayerFigure player) {
    String assetPath;
    switch (player.playerType) {
      case 'goalkeeper':
        assetPath = "assets/images/player1.png";
        break;
      case 'referee':
        assetPath = "assets/images/player1.png";
        break;
      case 'player':
      default:
        assetPath = "assets/images/player1.png";
    }
    
    return Image.asset(
      assetPath,
      width: player.size,
      height: player.size,
      color: player.jerseyColor,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Football Match Analysis', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.green[800],
        actions: [
          IconButton(icon: Icon(Icons.upload_file), onPressed: pickVideo),
          IconButton(icon: Icon(Icons.clear), onPressed: clearAll),
          IconButton(icon: Icon(Icons.save), onPressed: exportVideo3),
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
          ? Center(child: Text("Select a football video to analyze"))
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
                      setState(() {
                        final index = players.indexOf(selectedPlayer!);
                        players[index] = selectedPlayer!.copyWith(
                          position: details.localPosition,
                        );
                        selectedPlayer = players[index];
                      });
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
                      if (_showFieldGrid) _buildFootballField(),
                      CustomPaint(
                        painter: DrawingPainter(
                          isVideoPaused: _controller != null && !_controller!.value.isPlaying, 
                          currentDrawing: currentDrawing,
                          drawings: drawings,
                          arrows: arrows,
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
                            onTap: () {
                              setState(() {
                                selectedPlayer = player;
                                showPlayerControls = true;
                              });
                            },
                            onPanUpdate: (details) {
                              setState(() {
                                final index = players.indexOf(player);
                                if (index != -1) {
                                  players[index].position += details.delta;
                                }
                              });
                            },
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                _buildPlayerIcon(player),
                                Text(
                                  player.playerNumber.toString(),
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: player.size * 0.3,
                                    fontWeight: FontWeight.bold,
                                    shadows: [
                                      Shadow(
                                        color: Colors.black,
                                        blurRadius: 2,
                                        offset: Offset(1, 1),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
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
                      decoration: BoxDecoration(
                        color: Colors.green[800]!.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(8),
                      ),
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
                    color: Colors.green[900]!.withOpacity(0.8),
                    padding: EdgeInsets.all(8),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            IconButton(
                              icon: Icon(Icons.sports_soccer, color: Colors.white),
                              onPressed: () => addPlayer(playerType: 'player'),
                              tooltip: 'Add Player',
                            ),
                            IconButton(
                              icon: Icon(Icons.security, color: Colors.yellow),
                              onPressed: () => addPlayer(playerType: 'goalkeeper'),
                              tooltip: 'Add Goalkeeper',
                            ),
                            IconButton(
                              icon: Icon(Icons.gavel, color: Colors.black),
                              onPressed: () => addPlayer(playerType: 'referee'),
                              tooltip: 'Add Referee',
                            ),
                            IconButton(
                              icon: Icon(Icons.arrow_forward, color: Colors.white),
                              onPressed: addArrow,
                              tooltip: 'Add Arrow',
                            ),
                            IconButton(
                              icon: Icon(
                                _showFieldGrid ? Icons.grid_on : Icons.grid_off,
                                color: Colors.white,
                              ),
                              onPressed: () => setState(() => _showFieldGrid = !_showFieldGrid),
                              tooltip: 'Toggle Field Grid',
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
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
                            },
                            onTypeChanged: (type) {
                              setState(() {
                                final index = players.indexOf(selectedPlayer!);
                                players[index] = selectedPlayer!.copyWith(
                                  playerType: type,
                                  jerseyColor: type == 'goalkeeper' 
                                      ? Colors.yellow 
                                      : selectedPlayer!.jerseyColor,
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
              color: Colors.green[900],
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
                    dropdownColor: Colors.green[800],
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

  Widget _buildFootballField() {
    return IgnorePointer(
      child: CustomPaint(
        painter: FieldPainter(),
        size: Size.infinite,
      ),
    );
  }
}

class FieldPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.green[700]!.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    // Draw field boundaries
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);

    // Draw center line
    canvas.drawLine(
      Offset(size.width / 2, 0),
      Offset(size.width / 2, size.height),
      paint,
    );

    // Draw center circle
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      size.width * 0.1,
      paint,
    );

    // Draw penalty areas
    final penaltyWidth = size.width * 0.2;
    final penaltyHeight = size.height * 0.3;
    
    // Left penalty area
    canvas.drawRect(
      Rect.fromLTWH(0, (size.height - penaltyHeight) / 2, penaltyWidth, penaltyHeight),
      paint,
    );

    // Right penalty area
    canvas.drawRect(
      Rect.fromLTWH(size.width - penaltyWidth, (size.height - penaltyHeight) / 2, penaltyWidth, penaltyHeight),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class DrawingPainter extends CustomPainter {
  final List<Offset> currentDrawing;
  final List<DrawingElement> drawings;
  final List<ArrowFigure> arrows;
  final double currentTime;
  final Color color;
  final double strokeWidth;
  final bool isVideoPaused;

  DrawingPainter({
    required this.currentDrawing,
    required this.drawings,
    required this.arrows,
    required this.currentTime,
    required this.color,
    required this.strokeWidth,
    required this.isVideoPaused,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Draw field markings
    final fieldPaint = Paint()
      ..color = Colors.white.withOpacity(0.5)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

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
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );
    }

    // Draw all saved drawings that are active at current time
    for (final drawing in drawings) {
      final shouldShow = currentTime >= drawing.startTime && currentTime <= drawing.endTime;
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
    }

    // Draw arrows
    for (final arrow in arrows) {
      if (currentTime >= arrow.startTime && currentTime <= arrow.endTime) {
        _drawArrow(canvas, arrow);
      }
    }
  }

  void _drawArrow(Canvas canvas, ArrowFigure arrow) {
    final center = arrow.position;
    final size = arrow.size;
    final paint = Paint()
      ..color = Colors.yellow
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(arrow.rotation);

    final start = Offset(-size / 2, 0);
    final end = Offset(size / 2 * 0.7, 0);

    // Draw arrow line
    canvas.drawLine(start, end, paint);

    // Draw arrowhead
    final arrowHeadSize = size * 0.3;
    final path = Path();
    path.moveTo(end.dx, end.dy);
    path.lineTo(end.dx - arrowHeadSize, end.dy - arrowHeadSize);
    path.moveTo(end.dx, end.dy);
    path.lineTo(end.dx - arrowHeadSize, end.dy + arrowHeadSize);
    canvas.drawPath(path, paint);

    // Draw circle at base
    canvas.drawCircle(Offset(0, 0), size * 0.05, Paint()..color = Colors.yellow);

    canvas.restore();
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