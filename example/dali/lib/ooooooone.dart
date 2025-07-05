// import 'dart:typed_data';
// import 'dart:ui' as ui;
// import 'dart:io';
// import 'dart:math';
// import 'package:flutter/material.dart';
// import 'package:video_player/video_player.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
// import 'package:file_picker/file_picker.dart';
// import 'package:saver_gallery/saver_gallery.dart';


// class PlayerFigure {
//   final Offset position;
//   final double startTime, endTime;
//   final int playerNumber;
//   final Color jerseyColor;
//   final bool isMoving;
//   final Offset? moveTarget;
//   final double size;

//   PlayerFigure({
//     required this.position,
//     required this.startTime,
//     required this.endTime,
//     required this.playerNumber,
//     this.jerseyColor = Colors.blue,
//     this.isMoving = false,
//     this.moveTarget,
//     this.size = 50.0,
//   });

//   PlayerFigure copyWith({
//     Offset? position,
//     double? startTime,
//     double? endTime,
//     int? playerNumber,
//     Color? jerseyColor,
//     bool? isMoving,
//     Offset? moveTarget,
//     double? size,
//   }) {
//     return PlayerFigure(
//       position: position ?? this.position,
//       startTime: startTime ?? this.startTime,
//       endTime: endTime ?? this.endTime,
//       playerNumber: playerNumber ?? this.playerNumber,
//       jerseyColor: jerseyColor ?? this.jerseyColor,
//       isMoving: isMoving ?? this.isMoving,
//       moveTarget: moveTarget ?? this.moveTarget,
//       size: size ?? this.size,
//     );
//   }
// }

// class DrawingElement {
//   final List<Offset> points;
//   final double startTime, endTime;
//   final Color color;
//   final double strokeWidth;

//   DrawingElement({
//     required this.points,
//     required this.startTime,
//     required this.endTime,
//     this.color = Colors.red,
//     this.strokeWidth = 3.0,
//   });
// }

// class VE2 extends StatefulWidget {
//   @override
//   State createState() => _VE2State();
// }
// class _Sticker {
//   final IconData icon;
//   final Offset position;
//   final double startTime, endTime;
//   _Sticker(this.icon, this.position, this.startTime, this.endTime);
// }

// class _Line {
//   final Offset p1, p2;
//   final double startTime, endTime;
//   _Line(this.p1, this.p2, this.startTime, this.endTime);
// }

// class _VE2State extends State<VE2> {
//   VideoPlayerController? _controller;
//   String? _videoPath;
//   List<PlayerFigure> players = [];
//   List<DrawingElement> drawings = [];
//   List<Offset> currentDrawing = [];
//   List<_Sticker> stickers = [];
//   List<_Line> timedLines = [];
//     // List<_Sticker> stickers = [];

//   double playbackSpeed = 1.0;
//   bool isFrameByFrame = false;
//   int currentFrame = 0;
//   double frameDuration = 1/30;
//   List<double> frameTimes = [];
//   PlayerFigure? selectedPlayer;
//   bool isDrawing = false;
//   Color currentDrawingColor = Colors.red;
//   double currentStrokeWidth = 3.0;
//   int nextPlayerNumber = 1;

//   @override
//   void initState() {
//     super.initState();
//   }

//   @override
//   void dispose() {
//     _controller?.dispose();
//     super.dispose();
//   }

//   void _updateFrameTimes() {
//     if (_controller == null || !_controller!.value.isInitialized) return;
    
//     final duration = _controller!.value.duration;
//     if (duration.inMilliseconds == 0) return;
    
//     final fps = _controller!.value.size.width > 0 
//       ? _controller!.value.size.width / _controller!.value.size.height * 30 
//       : 30;
    
//     frameDuration = 1 / fps;
//     frameTimes = List.generate((duration.inSeconds * fps).ceil(), 
//       (i) => i * frameDuration);
    
//     if (isFrameByFrame) {
//       final position = _controller!.value.position.inMilliseconds / 1000;
//       currentFrame = frameTimes.indexWhere((t) => t >= position);
//       if (currentFrame < 0) currentFrame = frameTimes.length - 1;
//     }
//   }

//   Future pickVideo() async {
//     final res = await FilePicker.platform.pickFiles(type: FileType.video);
//     if (res?.files.single.path != null) {
//       _videoPath = res!.files.single.path;
//       _controller?.dispose();
//       _controller = VideoPlayerController.file(File(_videoPath!))
//         ..addListener(_updateFrameTimes);
//       await _controller!.initialize();
//       _updateFrameTimes();
//       setState(() {});
//     }
//   }

//   void clearAll() {
//     players.clear();
//     drawings.clear();
//     currentDrawing.clear();
//     selectedPlayer = null;
//     setState(() {});
//   }

//   void changeSpeed(double s) {
//     playbackSpeed = s;
//     _controller?.setPlaybackSpeed(s);
//     setState(() {});
//   }

//   void addPlayer() {
//     if (_controller == null) return;
//     final now = _controller!.value.position.inSeconds.toDouble();
//     final newPlayer = PlayerFigure(
//       position: Offset(100, 100),
//       startTime: now,
//       endTime: now + 5.0, // Default 5 second duration
//       playerNumber: nextPlayerNumber++,
//       jerseyColor: Colors.primaries[nextPlayerNumber % Colors.primaries.length],
//     );
//     players.add(newPlayer);
//     selectedPlayer = newPlayer;
//     setState(() {});
//   }

//   void toggleFrameByFrame() {
//     isFrameByFrame = !isFrameByFrame;
//     if (isFrameByFrame && _controller != null) {
//       _controller!.pause();
//     }
//     setState(() {});
//   }

//   void goToNextFrame() {
//     if (!isFrameByFrame || frameTimes.isEmpty) return;
//     currentFrame = (currentFrame + 1) % frameTimes.length;
//     _controller!.seekTo(Duration(seconds: frameTimes[currentFrame].toInt()));
//     setState(() {});
//   }

//   void goToPrevFrame() {
//     if (!isFrameByFrame || frameTimes.isEmpty) return;
//     currentFrame = (currentFrame - 1) % frameTimes.length;
//     _controller!.seekTo(Duration(seconds: frameTimes[currentFrame].toInt()));
//     setState(() {});
//   }

//   void startDrawing(Offset position) {
//     if (selectedPlayer != null) return; // Don't draw if moving a player
//     isDrawing = true;
//     currentDrawing = [position];
//     setState(() {});
//   }

//   void updateDrawing(Offset position) {
//     if (!isDrawing) return;
//     currentDrawing.add(position);
//     setState(() {});
//   }

//   void endDrawing() {
//     if (!isDrawing || currentDrawing.length < 2) {
//       isDrawing = false;
//       currentDrawing.clear();
//       return;
//     }
    
//     final now = _controller?.value.position.inSeconds.toDouble() ?? 0;
//     drawings.add(DrawingElement(
//       points: List.from(currentDrawing),
//       startTime: now,
//       endTime: now + 5.0, // Default 5 second duration
//       color: currentDrawingColor,
//       strokeWidth: currentStrokeWidth,
//     ));
    
//     isDrawing = false;
//     currentDrawing.clear();
//     setState(() {});
//   }

//   Future<void> exportVideo() async {
//   if (_controller == null || _videoPath == null) return;

//   final temp = await getTemporaryDirectory();
//   final originalFile = File(_videoPath!);
//   final originalDir = originalFile.parent.path;
//   final outPath = '$originalDir/edited_video_${DateTime.now().millisecondsSinceEpoch}.mp4';

//   final overlaysDir = Directory('${temp.path}/overlays');
//   if (await overlaysDir.exists()) {
//     await overlaysDir.delete(recursive: true);
//   }
//   await overlaysDir.create();

//   Map<int, List<int>> frameOverlays = {};
//   final videoSize = _controller!.value.size;

//   // Process players
//   for (var player in players) {
//     final startFrame = (player.startTime / frameDuration).floor();
//     final endFrame = (player.endTime / frameDuration).ceil();

//     for (int frame = startFrame; frame <= endFrame; frame++) {
//       if (frame >= 0 && frame < frameTimes.length) {
//         final overlay = await _createPlayerOverlay(player, videoSize);
//         frameOverlays[frame] = overlay;
//       }
//     }
//   }

//   // Process drawings
//   for (var drawing in drawings) {
//     final startFrame = (drawing.startTime / frameDuration).floor();
//     final endFrame = (drawing.endTime / frameDuration).ceil();

//     for (int frame = startFrame; frame <= endFrame; frame++) {
//       if (frame >= 0 && frame < frameTimes.length) {
//         final overlay = await _createDrawingOverlay(drawing, videoSize);
//         if (frameOverlays.containsKey(frame)) {
//           // Combine with existing overlay
//           frameOverlays[frame] = await _combineOverlays(
//             frameOverlays[frame]!, 
//             overlay,
//             videoSize
//           );
//         } else {
//           frameOverlays[frame] = overlay;
//         }
//       }
//     }
//   }

//   // Process lines and stickers (your existing code)
//   // ...

//   // Save all overlay images
//   for (var entry in frameOverlays.entries) {
//     final path = '${overlaysDir.path}/overlay_${entry.key}.png';
//     await File(path).writeAsBytes(entry.value);
//   }

//   // Rest of your FFmpeg command construction
//   // ...
// }
// Future<List<int>> _combineOverlays(List<int> base, List<int> overlay, Size size) async {
//   final recorder = ui.PictureRecorder();
//   final canvas = Canvas(recorder);
  
//   // Convert List<int> to Uint8List
//   final baseUint8 = Uint8List.fromList(base);
//   final overlayUint8 = Uint8List.fromList(overlay);
  
//   // Draw base image
//   final baseImage = await decodeImageFromList(baseUint8);
//   canvas.drawImage(baseImage, Offset.zero, Paint());
  
//   // Draw overlay
//   final overlayImage = await decodeImageFromList(overlayUint8);
//   canvas.drawImage(overlayImage, Offset.zero, Paint());
  
//   final picture = recorder.endRecording();
//   final image = await picture.toImage(size.width.toInt(), size.height.toInt());
//   final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
//   return byteData!.buffer.asUint8List();
// }
//   Future<List<int>> _createOverlayImage({_Line? line, _Sticker? sticker}) async {
//     final rc = ui.PictureRecorder();
//     final canvas = Canvas(rc);
//     final size = _controller!.value.size;

//     canvas.drawRect(
//       Rect.fromLTWH(0, 0, size.width, size.height), 
//       Paint()..color = Colors.transparent
//     );

//     if (line != null) {
//       final p = Paint()..color = Colors.red..strokeWidth = 5.0;
//       canvas.drawLine(line.p1, line.p2, p);
//     }

//     if (sticker != null) {
//       final tp = TextPainter(
//         text: TextSpan(
//           text: String.fromCharCode(sticker.icon.codePoint),
//           style: TextStyle(
//             fontSize: 80, 
//             fontFamily: sticker.icon.fontFamily, 
//             color: Colors.yellow
//           ),
//         ),
//         textDirection: TextDirection.ltr,
//       );
//       tp.layout();
//       tp.paint(canvas, sticker.position);
//     }

//     final pict = rc.endRecording();
//     final img = await pict.toImage(size.width.toInt(), size.height.toInt());
//     final bd = await img.toByteData(format: ui.ImageByteFormat.png);
//     return bd!.buffer.asUint8List();
//   }


//   Future<List<int>> _createPlayerOverlay(PlayerFigure player, Size videoSize) async {
//     final recorder = ui.PictureRecorder();
//     final canvas = Canvas(recorder);
//     final size = player.size;
//     final center = player.position;

//     // Draw player body (circle)
//     canvas.drawCircle(
//       center, 
//       size / 2, 
//       Paint()..color = player.jerseyColor.withOpacity(0.7)
//     );

//     // Draw player number
//     final textPainter = TextPainter(
//       text: TextSpan(
//         text: player.playerNumber.toString(),
//         style: TextStyle(
//           color: Colors.white,
//           fontSize: size * 0.4,
//           fontWeight: FontWeight.bold,
//         ),
//       ),
//       textDirection: TextDirection.ltr,
//     );
//     textPainter.layout();
//     textPainter.paint(
//       canvas, 
//       Offset(
//         center.dx - textPainter.width / 2,
//         center.dy - textPainter.height / 2,
//       ),
//     );

//     // Draw direction indicator if moving
//     if (player.isMoving && player.moveTarget != null) {
//       final angle = atan2(
//         player.moveTarget!.dy - center.dy,
//         player.moveTarget!.dx - center.dx,
//       );
      
//       canvas.drawCircle(
//         Offset(
//           center.dx + cos(angle) * size * 0.6,
//           center.dy + sin(angle) * size * 0.6,
//         ),
//         size * 0.1,
//         Paint()..color = Colors.white,
//       );
//     }

//     final picture = recorder.endRecording();
//     final image = await picture.toImage(
//       videoSize.width.toInt(),
//       videoSize.height.toInt(),
//     );
//     final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
//     return byteData!.buffer.asUint8List();
//   }

//   Future<List<int>> _createDrawingOverlay(DrawingElement drawing, Size videoSize) async {
//     final recorder = ui.PictureRecorder();
//     final canvas = Canvas(recorder);

//     // Draw all points
//     final path = Path()..moveTo(drawing.points.first.dx, drawing.points.first.dy);
//     for (final point in drawing.points.skip(1)) {
//       path.lineTo(point.dx, point.dy);
//     }

//     canvas.drawPath(
//       path,
//       Paint()
//         ..color = drawing.color
//         ..strokeWidth = drawing.strokeWidth
//         ..style = PaintingStyle.stroke
//         ..strokeCap = StrokeCap.round,
//     );

//     final picture = recorder.endRecording();
//     final image = await picture.toImage(
//       videoSize.width.toInt(),
//       videoSize.height.toInt(),
//     );
//     final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
//     return byteData!.buffer.asUint8List();
//   }

//   void _handlePlayerTap(PlayerFigure player) {
//     setState(() {
//       selectedPlayer = player;
//     });
//   }

//   void _updatePlayerPosition(Offset newPosition) {
//     if (selectedPlayer == null) return;
    
//     setState(() {
//       final index = players.indexOf(selectedPlayer!);
//       players[index] = selectedPlayer!.copyWith(
//         position: newPosition,
//         isMoving: false,
//         moveTarget: null,
//       );
//       selectedPlayer = players[index];
//     });
//   }

//   void _setPlayerMovement(Offset target) {
//     if (selectedPlayer == null) return;
    
//     setState(() {
//       final index = players.indexOf(selectedPlayer!);
//       players[index] = selectedPlayer!.copyWith(
//         isMoving: true,
//         moveTarget: target,
//         endTime: _controller?.value.position.inSeconds.toDouble() ?? selectedPlayer!.endTime,
//       );
//       selectedPlayer = players[index];
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(isFrameByFrame ? 'Frame-by-Frame Editor' : 'Video Editor'),
//         actions: [
//           IconButton(icon: Icon(Icons.upload_file), onPressed: pickVideo),
//           IconButton(icon: Icon(Icons.clear), onPressed: clearAll),
//           IconButton(icon: Icon(Icons.save), onPressed: exportVideo),
//           IconButton(
//             icon: Icon(isFrameByFrame ? Icons.video_settings : Icons.abc),
//             onPressed: toggleFrameByFrame,
//           ),
//         ],
//       ),
//       body: _controller == null || !_controller!.value.isInitialized
//           ? Center(child: Text("No video selected"))
//           : Stack(
//               children: [
//                 GestureDetector(
//                   onTapDown: (details) {
//                     if (selectedPlayer != null) {
//                       _setPlayerMovement(details.localPosition);
//                     }
//                   },
//                   onPanStart: (details) {
//                     if (selectedPlayer == null) {
//                       startDrawing(details.localPosition);
//                     }
//                   },
//                   onPanUpdate: (details) {
//                     if (selectedPlayer != null) {
//                       _updatePlayerPosition(details.localPosition);
//                     } else if (isDrawing) {
//                       updateDrawing(details.localPosition);
//                     }
//                   },
//                   onPanEnd: (details) {
//                     endDrawing();
//                   },
//                   child: Stack(
//                     children: [
//                       AspectRatio(
//                         aspectRatio: _controller!.value.aspectRatio,
//                         child: VideoPlayer(_controller!),
//                       ),
//                       CustomPaint(
//                         painter: DrawingPainter(
//                           currentDrawing: currentDrawing,
//                           drawings: drawings,
//                           currentTime: _controller?.value.position.inSeconds.toDouble() ?? 0,
//                           color: currentDrawingColor,
//                           strokeWidth: currentStrokeWidth,
//                         ),
//                         size: Size.infinite,
//                       ),
//                       ...players.map((player) {
//                       //   final bool isActive = (_controller?.value.position.inSeconds.toDouble() ?? 0 >= player.startTime) &&
//                       // ((_controller?.value.position.inSeconds.toDouble() ?? 0) <= player.endTime);
                        
//                       //   if (!isActive) return Container();

//                         final progress = ((_controller?.value.position.inSeconds.toDouble() ?? 0) - player.startTime) / 
//                             (player.endTime - player.startTime);
                        
//                         final currentPos = player.isMoving && player.moveTarget != null
//                             ? Offset.lerp(player.position, player.moveTarget!, progress.clamp(0, 1))!
//                             : player.position;

//                         return Positioned(
//                           left: currentPos.dx - player.size / 2,
//                           top: currentPos.dy - player.size / 2,
//                           child: GestureDetector(
//                             onTap: () => _handlePlayerTap(player),
//                             onPanUpdate: (details) {
//                               _updatePlayerPosition(Offset(
//                                 currentPos.dx + details.delta.dx,
//                                 currentPos.dy + details.delta.dy,
//                               ));
//                             },
//                             child: Container(
//                               width: player.size,
//                               height: player.size,
//                               decoration: BoxDecoration(
//                                 color: player.jerseyColor.withOpacity(0.7),
//                                 shape: BoxShape.circle,
//                                 border: Border.all(
//                                   color: selectedPlayer == player ? Colors.yellow : Colors.transparent,
//                                   width: 3,
//                                 ),
//                               ),
//                               child: Center(
//                                 child: Text(
//                                   player.playerNumber.toString(),
//                                   style: TextStyle(
//                                     color: Colors.white,
//                                     fontSize: player.size * 0.4,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ),
//                         );
//                       }).toList(),
//                     ],
//                   ),
//                 ),
//                 if (isFrameByFrame && frameTimes.isNotEmpty)
//                   Positioned(
//                     top: 20,
//                     left: 20,
//                     child: Container(
//                       padding: EdgeInsets.all(8),
//                       color: Colors.black54,
//                       child: Text(
//                         'Frame: $currentFrame/${frameTimes.length - 1}\n'
//                         'Time: ${frameTimes[currentFrame].toStringAsFixed(2)}s',
//                         style: TextStyle(color: Colors.white),
//                       ),
//                     ),
//                   ),
//                 Positioned(
//                   bottom: 0,
//                   left: 0,
//                   right: 0,
//                   child: Container(
//                     color: Colors.black54,
//                     padding: EdgeInsets.all(8),
//                     child: Column(
//                       children: [
//                         Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceAround,
//                           children: [
//                             IconButton(
//                               icon: Icon(Icons.person_add, color: Colors.white),
//                               onPressed: addPlayer,
//                               tooltip: 'Add Player',
//                             ),
//                             ColorPickerButton(
//                               currentColor: currentDrawingColor,
//                               onColorChanged: (color) {
//                                 setState(() {
//                                   currentDrawingColor = color;
//                                 });
//                               },
//                             ),
//                             StrokeWidthSelector(
//                               currentWidth: currentStrokeWidth,
//                               onWidthChanged: (width) {
//                                 setState(() {
//                                   currentStrokeWidth = width;
//                                 });
//                               },
//                             ),
//                           ],
//                         ),
//                         if (selectedPlayer != null)
//                           PlayerControls(
//                             player: selectedPlayer!,
//                             onDurationChanged: (duration) {
//                               setState(() {
//                                 final index = players.indexOf(selectedPlayer!);
//                                 players[index] = selectedPlayer!.copyWith(
//                                   endTime: selectedPlayer!.startTime + duration,
//                                 );
//                                 selectedPlayer = players[index];
//                               });
//                             },
//                             onColorChanged: (color) {
//                               setState(() {
//                                 final index = players.indexOf(selectedPlayer!);
//                                 players[index] = selectedPlayer!.copyWith(
//                                   jerseyColor: color,
//                                 );
//                                 selectedPlayer = players[index];
//                               });
//                             },
//                           ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//       bottomNavigationBar: _controller == null || !_controller!.value.isInitialized
//           ? null
//           : Container(
//               color: Colors.black87,
//               padding: EdgeInsets.all(8),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceAround, 
//                 children: [
//                   if (isFrameByFrame) ...[
//                     IconButton(
//                       icon: Icon(Icons.skip_previous, color: Colors.white),
//                       onPressed: goToPrevFrame,
//                     ),
//                     IconButton(
//                       icon: Icon(Icons.skip_next, color: Colors.white),
//                       onPressed: goToNextFrame,
//                     ),
//                   ] else ...[
//                     IconButton(
//                       icon: Icon(
//                         _controller!.value.isPlaying 
//                           ? Icons.pause 
//                           : Icons.play_arrow, 
//                         color: Colors.white
//                       ),
//                       onPressed: () => setState(() {
//                         _controller!.value.isPlaying 
//                           ? _controller!.pause() 
//                           : _controller!.play();
//                       }),
//                     ),
//                   ],
//                   DropdownButton<double>(
//                     value: playbackSpeed,
//                     dropdownColor: Colors.grey[800],
//                     items: [0.25, 0.5, 0.75, 1.0, 1.5, 2.0].map((e) => 
//                       DropdownMenuItem<double>(
//                         value: e, 
//                         child: Text("${e}x", style: TextStyle(color: Colors.white))
//                       )
//                     ).toList(),
//                     onChanged: (v) => v != null ? changeSpeed(v) : null,
//                   ),
//                 ]
//               )
//             ),
//     );
//   }
// }

// class DrawingPainter extends CustomPainter {
//   final List<Offset> currentDrawing;
//   final List<DrawingElement> drawings;
//   final double currentTime;
//   final Color color;
//   final double strokeWidth;

//   DrawingPainter({
//     required this.currentDrawing,
//     required this.drawings,
//     required this.currentTime,
//     required this.color,
//     required this.strokeWidth,
//   });

//   @override
//   void paint(Canvas canvas, Size size) {
//     // Draw current active drawing
//     if (currentDrawing.isNotEmpty) {
//       final path = Path()..moveTo(currentDrawing.first.dx, currentDrawing.first.dy);
//       for (final point in currentDrawing.skip(1)) {
//         path.lineTo(point.dx, point.dy);
//       }
//       canvas.drawPath(
//         path,
//         Paint()
//           ..color = color
//           ..strokeWidth = strokeWidth
//           ..style = PaintingStyle.stroke
//           ..strokeCap = StrokeCap.round,
//       );
//     }

//     // Draw all saved drawings that are active at current time
//     for (final drawing in drawings) {
//       if (currentTime >= drawing.startTime && currentTime <= drawing.endTime) {
//         final path = Path()..moveTo(drawing.points.first.dx, drawing.points.first.dy);
//         for (final point in drawing.points.skip(1)) {
//           path.lineTo(point.dx, point.dy);
//         }
//         canvas.drawPath(
//           path,
//           Paint()
//             ..color = drawing.color
//             ..strokeWidth = drawing.strokeWidth
//             ..style = PaintingStyle.stroke
//             ..strokeCap = StrokeCap.round,
//         );
//       }
//     }
//   }

//   @override
//   bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
// }

// class ColorPickerButton extends StatelessWidget {
//   final Color currentColor;
//   final ValueChanged<Color> onColorChanged;

//   const ColorPickerButton({
//     required this.currentColor,
//     required this.onColorChanged,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return PopupMenuButton<Color>(
//       icon: Container(
//         width: 24,
//         height: 24,
//         decoration: BoxDecoration(
//           color: currentColor,
//           shape: BoxShape.circle,
//           border: Border.all(color: Colors.white),
//         ),
//       ),
//       itemBuilder: (context) => [
//         Colors.red,
//         Colors.blue,
//         Colors.green,
//         Colors.yellow,
//         Colors.orange,
//         Colors.purple,
//         Colors.white,
//         Colors.black,
//       ].map((color) => PopupMenuItem<Color>(
//         value: color,
//         child: Container(
//           width: 24,
//           height: 24,
//           color: color,
//         ),
//       )).toList(),
//       onSelected: onColorChanged,
//     );
//   }
// }

// class StrokeWidthSelector extends StatelessWidget {
//   final double currentWidth;
//   final ValueChanged<double> onWidthChanged;

//   const StrokeWidthSelector({
//     required this.currentWidth,
//     required this.onWidthChanged,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return PopupMenuButton<double>(
//       icon: Icon(Icons.line_weight, color: Colors.white),
//       itemBuilder: (context) => [1.0, 2.0, 3.0, 5.0, 8.0, 12.0].map((width) => 
//         PopupMenuItem<double>(
//           value: width,
//           child: Text(width.toStringAsFixed(1)),
//         )
//       ).toList(),
//       onSelected: onWidthChanged,
//     );
//   }
// }

// class PlayerControls extends StatelessWidget {
//   final PlayerFigure player;
//   final ValueChanged<double> onDurationChanged;
//   final ValueChanged<Color> onColorChanged;

//   const PlayerControls({
//     required this.player,
//     required this.onDurationChanged,
//     required this.onColorChanged,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: EdgeInsets.all(8),
//       margin: EdgeInsets.only(top: 8),
//       decoration: BoxDecoration(
//         color: Colors.black.withOpacity(0.5),
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'Player ${player.playerNumber}',
//             style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
//           ),
//           SizedBox(height: 8),
//           Row(
//             children: [
//               Text('Color:', style: TextStyle(color: Colors.white)),
//               SizedBox(width: 8),
//               ColorPickerButton(
//                 currentColor: player.jerseyColor,
//                 onColorChanged: onColorChanged,
//               ),
//             ],
//           ),
//           SizedBox(height: 8),
//           Row(
//             children: [
//               Text('Duration:', style: TextStyle(color: Colors.white)),
//               SizedBox(width: 8),
//               DropdownButton<double>(
//                 value: player.endTime - player.startTime,
//                 dropdownColor: Colors.grey[800],
//                 items: [1.0, 2.0, 5.0, 10.0, 30.0, 60.0].map((duration) => 
//                   DropdownMenuItem<double>(
//                     value: duration,
//                     child: Text(
//                       '${duration.toStringAsFixed(0)}s',
//                       style: TextStyle(color: Colors.white),
//                     ),
//                   )
//                 ).toList(),
//                 onChanged: (value) {
//                   if (value != null) onDurationChanged(value);
//                 },
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
// }