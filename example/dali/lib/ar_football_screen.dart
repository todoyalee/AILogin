// import 'package:flutter/material.dart';
// import 'package:ar_flutter_plugin/ar_flutter_plugin.dart';
// import 'package:ar_flutter_plugin/datatypes/node_types.dart';
// import 'package:ar_flutter_plugin/managers/ar_anchor_manager.dart';
// import 'package:ar_flutter_plugin/managers/ar_object_manager.dart';
// import 'package:ar_flutter_plugin/managers/ar_session_manager.dart';
// import 'package:ar_flutter_plugin/models/ar_node.dart';

// class ARFootballScreen extends StatefulWidget {
//   const ARFootballScreen({super.key});

//   @override
//   _ARFootballScreenState createState() => _ARFootballScreenState();
// }

// class _ARFootballScreenState extends State<ARFootballScreen> {
//   late ARSessionManager arSessionManager;
//   late ARObjectManager arObjectManager;
//   late ARAnchorManager arAnchorManager;

//   @override
//   void dispose() {
//     arSessionManager.dispose();
//     super.dispose();
//   }

//   void _onARViewCreated(
//       ARSessionManager sessionManager,
//       ARObjectManager objectManager,
//       ARAnchorManager anchorManager) {
//     arSessionManager = sessionManager;
//     arObjectManager = objectManager;
//     arAnchorManager = anchorManager;

//     arSessionManager.onInitialize(
//       showFeaturePoints: true,
//       showPlanes: true,
//       customPlaneTexturePath: "assets/football_pitch_texture.jpg",
//     );

//     // Add football field when plane detected
//     arSessionManager.onPlaneOrPointTap = _onPlaneTap;
//   }

//   Future<void> _onPlaneTap(List<ARHitTestResult> hitTestResults) async {
//     if (hitTestResults.isNotEmpty) {
//       final hit = hitTestResults.first;

//       // Create anchor
//       final anchor = ARPlaneAnchor(
//         name: "FootballPitch",
//         plane: hit.plane,
//       );
//       await arAnchorManager.addAnchor(anchor);

//       // Add football field
//       final fieldNode = ARNode(
//         type: NodeType.localGLTF2,
//         uri: "assets/football_pitch.glb",
//         position: Vector3(0, 0, 0),
//         scale: Vector3(0.5, 0.5, 0.5),
//       );
//       await arObjectManager.addNode(fieldNode);

//       // Add players
//       await Future.delayed(const Duration(seconds: 1));
//       await _addPlayer("assets/player.glb", Vector3(-2, 0, 0));
//       await _addPlayer("assets/player.glb", Vector3(2, 0, 0));
//       await _addPlayer("assets/goalkeeper.glb", Vector3(0, 0, 4));
//     }
//   }

//   Future<void> _addPlayer(String asset, Vector3 position) async {
//     final playerNode = ARNode(
//       type: NodeType.localGLTF2,
//       uri: asset,
//       position: position,
//       scale: Vector3(0.1, 0.1, 0.1),
//     );
//     await arObjectManager.addNode(playerNode);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text("Football AR", style: GoogleFonts.lato()),
//         backgroundColor: Colors.black87,
//       ),
//       body: ARView(
//         onARViewCreated: _onARViewCreated,
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: () => _addBall(),
//         child: const Icon(Icons.sports_soccer),
//         backgroundColor: Colors.green[700],
//       ),
//     );
//   }

//   void _addBall() {
//     final ballNode = ARNode(
//       type: NodeType.localGLTF2,
//       uri: "assets/football.glb",
//       position: Vector3(0, 0.5, 0),
//       scale: Vector3(0.05, 0.05, 0.05),
//     );
//     arObjectManager.addNode(ballNode);
//   }
// }