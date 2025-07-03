import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:dali/stat/scarppinnnng2/models/TeamOfTheWeek.dart';
import 'package:dali/stat/scarppinnnng2/models/TeamOfWeekTeam.dart';

import 'package:dali/stat/scarppinnnng2/models/RoundDetail.dart';
import 'package:dali/stat/scarppinnnng2/services/    api_service.dart';
import 'package:cross_file/cross_file.dart';

enum TacticalElementType { circle, triangle, dashedLine, freehand }

class TacticalElement {
  final TacticalElementType type;
  final Offset position; // Relative position (0.0-1.0)
  final Size size; // Relative size (0.0-1.0)
  final Color color;
  final double strokeWidth;
  final List<Offset>? freehandPoints; // Relative points (0.0-1.0)

  TacticalElement({
    required this.type,
    required this.position,
    required this.size,
    this.color = Colors.white,
    this.strokeWidth = 2.0,
    this.freehandPoints,
  });

  TacticalElement copyWith({
    TacticalElementType? type,
    Offset? position,
    Size? size,
    Color? color,
    double? strokeWidth,
    List<Offset>? freehandPoints,
  }) {
    return TacticalElement(
      type: type ?? this.type,
      position: position ?? this.position,
      size: size ?? this.size,
      color: color ?? this.color,
      strokeWidth: strokeWidth ?? this.strokeWidth,
      freehandPoints: freehandPoints ?? this.freehandPoints,
    );
  }
}

class TeamOfWeekScreen extends StatefulWidget {
  final String tournamentId;
  final String seasonId;

  const TeamOfWeekScreen({
    required this.tournamentId,
    required this.seasonId,
    Key? key,
  }) : super(key: key);

  @override
  _TeamOfWeekScreenState createState() => _TeamOfWeekScreenState();
}

class _TeamOfWeekScreenState extends State<TeamOfWeekScreen> {
  late Future<List<RoundDetail>> _roundsFuture;
  RoundDetail? _selectedRound;
  String _selectedFormation = '3-5-2';
  List<TeamOfWeekPlayer> _currentPlayers = [];
  List<Offset> _positions = []; // Relative positions (0.0-1.0)
  final GlobalKey _fieldKey = GlobalKey();
  List<TacticalElement> _tacticalElements = [];
  bool _showTacticalElements = true;
  TacticalElementType? _currentDrawingTool;
  List<Offset> _dragOffsets = [];
  bool _isDrawingFreehand = false;
  List<Offset> _currentFreehandPoints = []; // Absolute points during drawing
  Size? _drawingFieldSize; // Field size at start of drawing

  Offset? _currentFreehandStart;

  Color _currentColor = Colors.white;
  double _currentStrokeWidth = 2.0;
  Size? _fieldSize; // Current field size

  @override
  void initState() {
    super.initState();
    _roundsFuture = ApiService().fetchRounds2(widget.tournamentId, widget.seasonId);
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

  void _updateFormation(String newFormation) {
    setState(() {
      _selectedFormation = newFormation;
      _positions = _calculatePositions(_currentPlayers.length);
    });
  }

  List<Offset> _calculatePositions(int playerCount) {
    final positions = <Offset>[];
    final formationParts = _selectedFormation.split('-').map(int.parse).toList();
    
    // Goalkeeper position (bottom center)
    positions.add(const Offset(0.5, 0.9));
    
    // Defenders
    double yDefense = 0.7;
    for (int i = 0; i < formationParts[0]; i++) {
      final ratio = (i + 1) / (formationParts[0] + 1);
      positions.add(Offset(ratio, yDefense));
    }
    
    // Midfielders
    double yMidfield = 0.5;
    for (int i = 0; i < formationParts[1]; i++) {
      final ratio = (i + 1) / (formationParts[1] + 1);
      positions.add(Offset(ratio, yMidfield));
    }
    
    // Forwards
    double yAttack = 0.3;
    for (int i = 0; i < formationParts[2]; i++) {
      final ratio = (i + 1) / (formationParts[2] + 1);
      positions.add(Offset(ratio, yAttack));
    }
    
    return positions;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Team of the Week'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save_alt),
            onPressed: _saveFieldToGallery,
          ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: _shareTactics,
          ),
          IconButton(
            icon: Icon(_showTacticalElements 
                ? Icons.visibility 
                : Icons.visibility_off),
            onPressed: () => setState(() => _showTacticalElements = !_showTacticalElements),
          ),
        ],
      ),
      floatingActionButton: _buildDrawingTools(),
      body: FutureBuilder<List<RoundDetail>>(
        future: _roundsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No data available'));
          }
          
          final rounds = snapshot.data!;
          _selectedRound ??= rounds.first;
          if (_currentPlayers.isEmpty) {
            _currentPlayers = _selectedRound!.players.cast<TeamOfWeekPlayer>();
            _positions = _calculatePositions(_currentPlayers.length);
            _dragOffsets = List.filled(_currentPlayers.length, Offset.zero);
          }
          
          return Column(
            children: [
              _buildRoundSelector(rounds),
              _buildFormationSelector(),
              Expanded(
                child: _buildFootballField(),
              ),
            ],
          );
        },
      ),
    );
  }

    Widget _buildDrawingTools() {
      return Row(
        mainAxisAlignment: MainAxisAlignment.start  ,
        children: [
          // FloatingActionButton(
          //   heroTag: 'circleTool',
          //   mini: true,
          //   backgroundColor: _currentDrawingTool == TacticalElementType.circle 
          //       ? Colors.blue : Colors.grey,
          //   onPressed: () => setState(() {
          //     _currentDrawingTool = _currentDrawingTool == TacticalElementType.circle 
          //         ? null 
          //         : TacticalElementType.circle;
          //   }),
          //   child: const Icon(Icons.circle_outlined),
          // ),
          // const SizedBox(width: 10),
          // FloatingActionButton(
          //   heroTag: 'triangleTool',
          //   mini: true,
          //   backgroundColor: _currentDrawingTool == TacticalElementType.triangle 
          //       ? Colors.blue : Colors.grey,
          //   onPressed: () => setState(() {
          //     _currentDrawingTool = _currentDrawingTool == TacticalElementType.triangle 
          //         ? null 
          //         : TacticalElementType.triangle;
          //   }),
          //   child: const Icon(Icons.change_history),
          // ),
          const SizedBox(width: 10),
          // FloatingActionButton(
          //   heroTag: 'dashedLineTool',
          //   mini: true,
          //   backgroundColor: _currentDrawingTool == TacticalElementType.dashedLine 
          //       ? Colors.blue : Colors.grey,
          //   onPressed: () => setState(() {
          //     _currentDrawingTool = _currentDrawingTool == TacticalElementType.dashedLine 
          //         ? null 
          //         : TacticalElementType.dashedLine;
          //   }),
          //   child: const Icon(Icons.show_chart),
          // ),
          const SizedBox(width: 10),
          FloatingActionButton(
            heroTag: 'freehandTool',
            mini: true,
            backgroundColor: _currentDrawingTool == TacticalElementType.freehand 
                ? Colors.blue : Colors.grey,
            onPressed: () => setState(() {
              _currentDrawingTool = _currentDrawingTool == TacticalElementType.freehand 
                  ? null 
                  : TacticalElementType.freehand;
            }),
            child: const Icon(Icons.brush),
          ),
          const SizedBox(width: 10),
            // FloatingActionButton(
            //   heroTag: 'colorTool',
            //   mini: true,
            //   backgroundColor: _currentColor,
            //   onPressed: _changeColor,
            //   child: const Icon(Icons.color_lens, color: Colors.white),
            // ),
          const SizedBox(width: 10),
          FloatingActionButton(
            heroTag: 'deleteTool',
            mini: true,
            backgroundColor: Colors.red,
            onPressed: () => setState(() {
              _tacticalElements.clear();
              _currentFreehandPoints.clear();
            }),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
        ],
      );
    }

  void _handleFieldTap(TapDownDetails details) {
  if (_currentDrawingTool == null) return;
  
  final RenderBox? fieldBox = _fieldKey.currentContext?.findRenderObject() as RenderBox?;
  if (fieldBox == null) return;
  
  final fieldSize = fieldBox.size;
  final localPosition = details.localPosition;
    _drawingFieldSize = fieldBox.size;

  
  _drawingFieldSize = fieldSize;
  
  if (_currentDrawingTool == TacticalElementType.freehand) {
    setState(() {
      _isDrawingFreehand = true;
  _currentFreehandStart = localPosition;
      _currentFreehandPoints = [localPosition];    });
  } else {
    // For other elements, store relative position


    // Convert to relative coordinates (0.0-1.0)
    final relativePosition = Offset(
      localPosition.dx / fieldSize.width,
      localPosition.dy / fieldSize.height,
    );
    
    setState(() {
      _tacticalElements.add(TacticalElement(
        type: _currentDrawingTool!,
        position: Offset(
          localPosition.dx / fieldSize.width,
          localPosition.dy / fieldSize.height,
        ),
        size: Size.zero,
        color: _currentColor,
        strokeWidth: _currentStrokeWidth,
      ));
    });
  }
}
  void _handleFieldPanUpdate(DragUpdateDetails details) {
    if (_currentDrawingTool == TacticalElementType.freehand && _isDrawingFreehand) {
      setState(() {
        _currentFreehandPoints.add(details.localPosition);
      });
    }
  }

  void _handleFieldPanEnd(DragEndDetails details) {
  if (_currentDrawingTool == TacticalElementType.freehand && _isDrawingFreehand) {
    setState(() {
      _isDrawingFreehand = false;
      if (_currentFreehandPoints.isNotEmpty && _drawingFieldSize != null) {
        final relativePoints = _currentFreehandPoints.map((point) {
          return Offset(
            point.dx / _drawingFieldSize!.width,
            point.dy / _drawingFieldSize!.height,
          );
        }).toList();
        
        _tacticalElements.add(TacticalElement(
          type: TacticalElementType.freehand,
          position: Offset.zero, // This doesn't matter for freehand
          size: Size.zero,
          color: _currentColor,
          strokeWidth: _currentStrokeWidth,
          freehandPoints: relativePoints,
        ));
        _currentFreehandPoints.clear();
      }
    });
  }

  // void _changeColor() {
  //   showDialog(
  //     context: context,
  //     builder: (context) => AlertDialog(
  //       title: const Text('Choose color'),
  //       content: SingleChildScrollView(
  //         child: ColorPicker(
  //           pickerColor: _currentColor,
  //           onColorChanged: (color) => setState(() => _currentColor = color),
  //         ),
  //       ),
  //       actions: [
  //         TextButton(
  //           onPressed: () => Navigator.pop(context),
  //           child: const Text('OK'),
  //         ),
  //       ],
  //     ),
  //   );
  }

  Widget _buildRoundSelector(List<RoundDetail> rounds) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.green[800]!.withOpacity(0.8),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 6,
              offset: const Offset(0, 3),
            )
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Row(
          children: [
            const Icon(Icons.sports_soccer, color: Colors.white, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButtonHideUnderline(
                child: DropdownButton<RoundDetail>(
                  value: _selectedRound,
                  isExpanded: true,
                  dropdownColor: Colors.green[700],
                  icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                  elevation: 8,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                  items: rounds.map((round) {
                    return DropdownMenuItem<RoundDetail>(
                      value: round,
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.black26,
                            ),
                            child: Text(
                              round.roundName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Round ${round.roundName}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedRound = value;
                      _currentPlayers = value!.players.cast<TeamOfWeekPlayer>();
                      _positions = _calculatePositions(_currentPlayers.length);
                      _dragOffsets = List.filled(_currentPlayers.length, Offset.zero);
                    });
                  },
                  selectedItemBuilder: (context) {
                    return rounds.map((round) {
                      return Center(
                        child: Text(
                          'ROUND ${round.roundName}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                            shadows: [
                              Shadow(
                                blurRadius: 4,
                                color: Colors.black,
                                offset: Offset(1, 1),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList();
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormationSelector() {
    final formations = ['3-4-3', '3-5-2', '4-3-3', '4-4-2', '4-5-1', '5-3-2'];
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.green[800]!.withOpacity(0.8),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 6,
              offset: const Offset(0, 3),
            )
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Row(
          children: [
            const Icon(Icons.format_list_numbered, color: Colors.white, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedFormation,
                  isExpanded: true,
                  dropdownColor: Colors.green[700],
                  icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                  elevation: 8,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                  items: formations.map((formation) {
                    final parts = formation.split('-');
                    return DropdownMenuItem<String>(
                      value: formation,
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.black26,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: parts.map((num) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 4),
                                  child: Text(
                                    num,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            formation,
                            style: const TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      _updateFormation(value);
                    }
                  },
                  selectedItemBuilder: (context) {
                    return formations.map((formation) {
                      return Center(
                        child: Text(
                          formation,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                            shadows: [
                              Shadow(
                                blurRadius: 4,
                                color: Colors.black,
                                offset: Offset(1, 1),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList();
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

Widget _buildFootballField() {
  return RepaintBoundary(
    key: _fieldKey,
    child: LayoutBuilder(
      builder: (context, constraints) {
        // Store field size for coordinate 
        // conversion
         final pitchWidth = constraints.maxWidth;
      final pitchHeight = constraints.maxHeight;
      final lineColor = Colors.white.withOpacity(0.8);
      const lineWidth = 2.0;  
        _fieldSize = Size(constraints.maxWidth, constraints.maxHeight);
        
        return GestureDetector(
          onTapDown: _handleFieldTap,
          onPanUpdate: _handleFieldPanUpdate,
          onPanEnd: _handleFieldPanEnd,
          child: Container(
            width: constraints.maxWidth, // Ensure full width
            height: constraints.maxHeight, // Ensure full height
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.green[700]!, Colors.green[400]!],
              ),
            ),
            child: Stack(
              children: [
                // Field markings - full width
               Positioned(
            top: 0,
            bottom: 0,
            left: pitchWidth / 2 - lineWidth / 2,
            child: VerticalDivider(
              color: lineColor,
              thickness: lineWidth,
              width: lineWidth,
            ),
          ),

          // Center circle
          Center(
            child: Container(
              width: pitchWidth * 0.2,
              height: pitchWidth * 0.2,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: lineColor, width: lineWidth),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: pitchWidth * 0.2,
            child: Container(
              width: pitchWidth * 0.6,
              height: pitchHeight * 0.2,
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(color: lineColor, width: lineWidth),
                  right: BorderSide(color: lineColor, width: lineWidth),
                  bottom: BorderSide(color: lineColor, width: lineWidth),
                ),
              ),
              child: Stack(
                children: [
                  // Top goal area
                  Positioned(
                    bottom: 70,
                    left: pitchWidth * 0.15,
                    child: Container(
                      width: pitchWidth * 0.3,
                      height: pitchHeight * 0.08,
                      decoration: BoxDecoration(
                        border: Border(
                          left: BorderSide(color: lineColor, width: lineWidth),
                          right: BorderSide(color: lineColor, width: lineWidth),
                          bottom: BorderSide(color: lineColor, width: lineWidth),
                        ),
                      ),
                    ),
                  ),
                  
                  // Top goal
                  Positioned(
                    top: 0,
                    left: pitchWidth * 0.3,
                    child: Container(
                      width: pitchWidth * 0.1,
                      height: 1,
                      decoration: BoxDecoration(
                        color: lineColor,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom penalty area (mirror of top)
          Positioned(
            bottom: -2,
            left: pitchWidth * 0.2,
            child: Container(
              width: pitchWidth * 0.6,
              height: pitchHeight * 0.2,
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(color: lineColor, width: lineWidth),
                  right: BorderSide(color: lineColor, width: lineWidth),
                  top: BorderSide(color: lineColor, width: lineWidth),
                ),
              ),
              child: Stack(
                children: [
                  // Bottom goal area
                  Positioned(
                                        top: 60,

                    left: pitchWidth * 0.15,
                    child: Container(
                      width: pitchWidth * 0.3,
                      height: pitchHeight * 0.08,
                      decoration: BoxDecoration(
                        border: Border(
                          left: BorderSide(color: lineColor, width: lineWidth),
                          right: BorderSide(color: lineColor, width: lineWidth),
                          top: BorderSide(color: lineColor, width: lineWidth),
                        ),
                      ),
                    ),
                  ),
                  
                  // Bottom goal
                  Positioned(
                    bottom: 0,
                    left: pitchWidth * 0.3,
                    child: Container(
                      width: pitchWidth * 0.1,
                      height: 4,
                      decoration: BoxDecoration(
                        color: lineColor,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Corner arcs (top-left)
          Positioned(
            top: 0,
            left: 0,
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(color: lineColor, width: lineWidth),
                  top: BorderSide(color: lineColor, width: lineWidth),
                ),
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(20),
                ),
              ),
            ),
          ),

         

              

            //   Positioned(
            //         bottom: 0,
            //         left: pitchWidth * 0.3,
            //         child: Container(
            //           width: pitchWidth * 0.1,
            //           height: 4,
            //           decoration: BoxDecoration(
            //             color: lineColor,
            //             borderRadius: BorderRadius.circular(2),
            //           ),
            //         ),
            //       ),
            //      Positioned(
            // top: 0,
            // left: 0,
            // child: Container(
            //   width: 20,
            //   height: 20,
            //   decoration: BoxDecoration(
            //     border: Border(
            //       left: BorderSide(color: lineColor, width: lineWidth),
            //       top: BorderSide(color: lineColor, width: lineWidth),
            //     ),
            //     borderRadius: BorderRadius.only(
            //       topRight: Radius.circular(20),
            //     ),
            //   ))),
                
                // Draw saved tactical elements
                if (_showTacticalElements)
                  for (final element in _tacticalElements)
                    _buildTacticalElement(element, constraints),
                
                // Draw active freehand
                if (_isDrawingFreehand)
                  Positioned.fill(
                    child: CustomPaint(
                      painter: FreehandPainter(
                        points: _currentFreehandPoints,
                        color: _currentColor,
                        strokeWidth: _currentStrokeWidth,
                      ),
                    ),
                  ),
                
                // Players on top
                for (int i = 0; i < _currentPlayers.length; i++)
                  _buildPlayerWidget(i, constraints),
              ],
            ),
          ),
        );
      },
    ),
  );
}

  Widget _buildTacticalElement(TacticalElement element, BoxConstraints constraints) {
    // Convert relative position/size to absolute pixels
    final absolutePosition = Offset(
      element.position.dx * constraints.maxWidth,
      element.position.dy * constraints.maxHeight,
    );
    
    final absoluteSize = Size(
      element.size.width * constraints.maxWidth,
      element.size.height * constraints.maxHeight,
    );
    
    return Positioned(
      left: absolutePosition.dx - absoluteSize.width / 2,
      top: absolutePosition.dy - absoluteSize.height / 2,
      child: GestureDetector(
        onPanUpdate: (details) {
          // Convert drag delta to relative
          final relativeDelta = Offset(
            details.delta.dx / constraints.maxWidth,
            details.delta.dy / constraints.maxHeight,
          );
          
          setState(() {
            final index = _tacticalElements.indexOf(element);
            _tacticalElements[index] = element.copyWith(
              position: element.position + relativeDelta,
            );
          });
        },
        child: CustomPaint(
          size: absoluteSize,
          painter: _TacticalElementPainter(
            element: element,
            fieldSize: Size(constraints.maxWidth, constraints.maxHeight),
          ),
        ),
      ),
    );
  }

  Future<void> _shareTactics() async {
    try {
      final renderObject = _fieldKey.currentContext?.findRenderObject();
      
      if (renderObject == null || renderObject is! RenderRepaintBoundary) {
        throw Exception('RenderRepaintBoundary not found. '
            'Is your widget wrapped in RepaintBoundary?');
      }

      final boundary = renderObject;
      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final ByteData? byteData = 
          await image.toByteData(format: ui.ImageByteFormat.png);
      
      if (byteData == null) throw Exception('Failed to get image bytes');
      
      final Uint8List pngBytes = byteData.buffer.asUint8List();
      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/tactics_${DateTime.now().millisecondsSinceEpoch}.png');
      await file.writeAsBytes(pngBytes);

      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'My Football Tactics - ${_selectedRound?.roundName}',
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error sharing: $e')),
      );
    }
  }

  Widget _buildPlayerWidget(int index, BoxConstraints constraints) {
    final player = _currentPlayers[index];
    final pos = _positions[index];
    
    return Positioned(
      left: pos.dx * constraints.maxWidth - 42.5,
      top: pos.dy * constraints.maxHeight - 42.5,
      child: GestureDetector(
        onPanStart: (details) {
          _dragOffsets[index] = details.localPosition - const Offset(42.5, 42.5);
        },
        onPanUpdate: (details) {
          final RenderBox? fieldBox = _fieldKey.currentContext!.findRenderObject() as RenderBox?;
          if (fieldBox != null) {
            final localPosition = fieldBox.globalToLocal(details.globalPosition);
            final adjustedPosition = localPosition - _dragOffsets[index];
            
            setState(() {
              _positions[index] = Offset(
                (adjustedPosition.dx / fieldBox.size.width).clamp(0.0, 1.0),
                (adjustedPosition.dy / fieldBox.size.height).clamp(0.0, 1.0),
              );
            });
          }
        },
        child: _PlayerAvatar(player: player), 
      ),
    );
  }

  Widget _drawFieldMarkings(BoxConstraints constraints) {
    return CustomPaint(
      painter: _FieldPainter(),
      size: Size(constraints.maxWidth, constraints.maxHeight),
    );
  }
}

class _PlayerAvatar extends StatelessWidget {
  final TeamOfWeekPlayer player;
  
  const _PlayerAvatar({
    required this.player,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Player Avatar with Image
        Tooltip(
          message: player.playerName,
          preferBelow: false,
          verticalOffset: -60,
          child: Container(
            width: 85,
            height: 85,
            decoration: BoxDecoration(
              color: Colors.blue[800]!,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Player image with fallback icon
                player.imageUrl != null && player.imageUrl!.isNotEmpty
                    ? ClipOval(
                        child: Image.network(
                          player.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _buildFallbackIcon(),
                        ),
                      )
                    : _buildFallbackIcon(),
                
                // Player rating badge
                Positioned(
                  bottom: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      player.rating.toStringAsFixed(1),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        
        // Player name below the avatar
        const SizedBox(height: 8),
        SizedBox(
          width: 90,
          child: Text(
            player.playerName,
            style: const TextStyle(
              color: Colors.black87,
              fontWeight: FontWeight.bold,
              fontSize: 13,
              height: 1.2,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

String _getAbbreviatedName(String fullName) {
  final parts = fullName.split(' ');
  if (parts.isEmpty) return '';
  
  if (parts.length == 1) {
    return parts[0].length > 8 
        ? '${parts[0].substring(0, 7)}.' 
        : parts[0];
  }
  
  if (parts.length == 2) {
    return parts[1];
  }
  
  return '${parts[0][0]}. ${parts.last}';
}

Widget _buildFallbackIcon() {
  return Center(
    child: Icon(
      Icons.person,
      size: 40,
      color: Colors.white.withOpacity(0.8),
    ),
  );
}

class _FieldPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    
    // 1. Field boundary - full size
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
    
    // 2. Center circle
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      min(size.width, size.height) / 8,
      paint,
    );
    
    // 3. Center line - HORIZONTAL
    canvas.drawLine(
      Offset(0, size.height / 2),            // Left edge
      Offset(size.width, size.height / 2),    // Right edge
      paint,
    );
    
    // 4. Goal areas (cages) at TOP and BOTTOM
    final goalWidth = size.width / 3;
    final goalHeight = size.height / 6;
    
    // Top goal area (cage)
    canvas.drawRect(
      Rect.fromLTWH(
        size.width / 2 - goalWidth / 2,  // Center horizontally
        0,                               // Top of field
        goalWidth,
        goalHeight
      ),
      paint,
    );
    
    // Bottom goal area (cage)
    canvas.drawRect(
      Rect.fromLTWH(
        size.width / 2 - goalWidth / 2,  // Center horizontally
        size.height - goalHeight,         // Bottom of field
        goalWidth,
        goalHeight
      ),
      paint,
    );
    
    // 5. Goal nets - horizontal lines for visual effect
    final netPaint = Paint()
      ..color = Colors.white.withOpacity(0.5)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    
    // Draw nets in top goal
    for (double y = 0; y < goalHeight; y += goalHeight / 5) {
      canvas.drawLine(
        Offset(size.width / 2 - goalWidth / 2, y),
        Offset(size.width / 2 + goalWidth / 2, y),
        netPaint,
      );
    }
    
    // Draw nets in bottom goal
    for (double y = 0; y < goalHeight; y += goalHeight / 5) {
      canvas.drawLine(
        Offset(size.width / 2 - goalWidth / 2, size.height - goalHeight + y),
        Offset(size.width / 2 + goalWidth / 2, size.height - goalHeight + y),
        netPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _TacticalElementPainter extends CustomPainter {
  final TacticalElement element;
  final Size fieldSize;

  _TacticalElementPainter({required this.element, required this.fieldSize});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = element.color
      ..strokeWidth = element.strokeWidth
      ..style = PaintingStyle.stroke;
    
    final center = Offset(size.width / 2, size.height / 2);
    
    switch (element.type) {
      case TacticalElementType.circle:
        canvas.drawCircle(center, size.width / 2, paint);
        break;
        
      case TacticalElementType.triangle:
        final path = Path();
        path.moveTo(center.dx, center.dy - size.height / 1);
        path.lineTo(center.dx - size.width / 2, center.dy + size.height / 2);
        path.lineTo(center.dx + size.width / 2, center.dy + size.height / 2);
        path.close();
        canvas.drawPath(path, paint);
        break;
        
      case TacticalElementType.dashedLine:
        final dashWidth = 10.0;
        final dashSpace = 5.0;
        double startX = 0;
        
        while (startX < size.width) {
          canvas.drawLine(
            Offset(startX, size.height / 2),
            Offset(startX + dashWidth, size.height / 2),
            paint,
          );
          startX += dashWidth + dashSpace;
        }
        break;
        
      case TacticalElementType.freehand:
        if (element.freehandPoints != null && element.freehandPoints!.isNotEmpty) {
          paint.style = PaintingStyle.stroke;
          paint.strokeCap = StrokeCap.round;
          
          // Convert relative points to absolute
          for (int i = 0; i < element.freehandPoints!.length - 1; i++) {
            final start = Offset(
              element.freehandPoints![i].dx * fieldSize.width,
              element.freehandPoints![i].dy * fieldSize.height,
            );
            final end = Offset(
              element.freehandPoints![i + 1].dx * fieldSize.width,
              element.freehandPoints![i + 1].dy * fieldSize.height,
            );
            canvas.drawLine(start, end, paint);
          }
        }
        break;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class ColorPicker extends StatelessWidget {
  final Color pickerColor;
  final ValueChanged<Color> onColorChanged;
  
  const ColorPicker({
    required this.pickerColor,
    required this.onColorChanged,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 6,
      shrinkWrap: true,
      children: [
        Colors.white,
        Colors.red,
        Colors.green,
        Colors.blue,
        Colors.yellow,
        Colors.orange,
        Colors.purple,
        Colors.pink,
        Colors.teal,
        Colors.cyan,
        Colors.brown,
        Colors.grey,
      ].map((color) {
        return GestureDetector(
          onTap: () => onColorChanged(color),
          child: Container(
            color: color,
            margin: const EdgeInsets.all(2),
            child: color == pickerColor
                ? const Icon(Icons.check, color: Colors.white)
                : null,
          ),
        );
      }).toList(),
    );
  }
}
class FreehandPainter extends CustomPainter {
  final List<Offset> points;
  final Color color;
  final double strokeWidth;

  FreehandPainter({
    required this.points,
    this.color = Colors.white,
    this.strokeWidth = 2.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;
    
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // Draw directly without any conversion
    for (int i = 0; i < points.length - 1; i++) {
      canvas.drawLine(points[i], points[i + 1], paint);
    }
  }

  @override
  bool shouldRepaint(FreehandPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}