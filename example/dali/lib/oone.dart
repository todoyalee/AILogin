import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:file_picker/file_picker.dart';
import 'package:video_editor/video_editor.dart';

void main() => runApp(const VideoEditorApp());

class VideoEditorApp extends StatelessWidget {
  const VideoEditorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Video Editor',
      home: VideoEditorScreen(),
    );
  }
}

class VideoEditorScreen extends StatefulWidget {
  @override
  _VideoEditorScreenState createState() => _VideoEditorScreenState();
}

class _VideoEditorScreenState extends State<VideoEditorScreen> {
  VideoPlayerController? _controller;
  VideoEditorController? _videoEditorController;
  String? _videoPath;
  List<Shape> _shapes = [];
  ShapeType _selectedShape = ShapeType.line;
  Color _selectedColor = Colors.red;
  double _strokeWidth = 4.0;

  @override
  void dispose() {
    _controller?.dispose();
    _videoEditorController?.dispose();
    super.dispose();
  }

  Future<void> _pickVideo() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.video);
    if (result != null) {
      setState(() {
        _videoPath = result.files.single.path!;
        _controller = VideoPlayerController.file(File(_videoPath!))
          ..initialize().then((_) {
            setState(() {});
            _controller!.play();
          });
        
        // Initialize video editor controller
        _videoEditorController = VideoEditorController.file(
          File(_videoPath!),
          minDuration: const Duration(seconds: 1),
          maxDuration: const Duration(seconds: 60),
        );
      });
    }
  }

  void _addShape(Shape shape) {
    setState(() {
      _shapes.add(shape);
    });
  }

  Future<void> _exportVideo() async {
    if (_videoEditorController == null || _controller == null) return;

    // Render shapes to image
    final overlay = await _renderShapesToImage(_controller!.value.size);

    // Export video with overlay
    final config = VideoFFmpeg(
      overlay: overlay,
    );

    await _videoEditorController!.export(
      config: config,
      onCompleted: (file) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Exported to ${file.path}'))
        );
      },
      onError: (e, s) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e'))
        );
      },
    );
  }

  Future<Overlay> _renderShapesToImage(Size videoSize) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(
      recorder, 
      Rect.fromPoints(Offset.zero, Offset(videoSize.width, videoSize.height))
    );
    
    // Draw all shapes
    for (final shape in _shapes) {
      final paint = Paint()
        ..color = shape.color
        ..strokeWidth = shape.strokeWidth
        ..style = PaintingStyle.stroke;

      switch (shape.type) {
        case ShapeType.line:
          canvas.drawLine(
            Offset(shape.position.dx - 50, shape.position.dy),
            Offset(shape.position.dx + 50, shape.position.dy), 
            paint,
          );
          break;
        case ShapeType.circle:
          canvas.drawCircle(shape.position, 30, paint);
          break;
        case ShapeType.triangle:
          final path = Path()
            ..moveTo(shape.position.dx, shape.position.dy - 30)
            ..lineTo(shape.position.dx - 30, shape.position.dy + 30)
            ..lineTo(shape.position.dx + 30, shape.position.dy + 30)
            ..close();
          canvas.drawPath(path, paint);
          break;
      }
    }

    final picture = recorder.endRecording();
    final image = await picture.toImage(
      videoSize.width.toInt(), 
      videoSize.height.toInt()
    );
    
    return Overlay(
      image: image,
      size: videoSize,
    );
  }
  
  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    throw UnimplementedError();
  }

  // ... (rest of the code remains the same as previous solution)
}

// Shape Model and Painter
enum ShapeType { line, circle, triangle }

class Shape {
  final ShapeType type;
  final Offset position;
  final Color color;
  final double strokeWidth;

  Shape({
    required this.type,
    required this.position,
    required this.color,
    required this.strokeWidth,
  });
}

class ShapesPainter extends CustomPainter {
  final List<Shape> shapes;

  ShapesPainter(this.shapes);

  @override
  void paint(Canvas canvas, Size size) {
    for (final shape in shapes) {
      final paint = Paint()
        ..color = shape.color
        ..strokeWidth = shape.strokeWidth
        ..style = PaintingStyle.stroke;

      switch (shape.type) {
        case ShapeType.line:
          canvas.drawLine(
            Offset(shape.position.dx - 50, shape.position.dy),
            Offset(shape.position.dx + 50, shape.position.dy),
            paint,
          );
          break;
        case ShapeType.circle:
          canvas.drawCircle(shape.position, 30, paint);
          break;
        case ShapeType.triangle:
          final path = Path()
            ..moveTo(shape.position.dx, shape.position.dy - 30)
            ..lineTo(shape.position.dx - 30, shape.position.dy + 30)
            ..lineTo(shape.position.dx + 30, shape.position.dy + 30)
            ..close();
          canvas.drawPath(path, paint);
          break;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}