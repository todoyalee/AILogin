import 'dart:ui';

import 'package:flutter/material.dart';

class Connection {
  final String startPlayerId;
  final String endPlayerId;
  final Color color;

  Connection(this.startPlayerId, this.endPlayerId, [this.color = Colors.yellow]);
}