// lib/widgets/football_loader.dart

import 'package:flutter/material.dart';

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
