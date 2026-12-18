import 'package:flutter/material.dart';

class BallModel {
  Offset position;
  Offset velocity;
  final double radius;
  bool isActive;
  bool isReturning;

  BallModel({
    required this.position,
    required this.velocity,
    this.radius = 8.0,
    this.isActive = false,
    this.isReturning = false,
  });

  void updatePosition(double dt) {
    if (isActive) {
      position += velocity * dt;
    }
  }

  BallModel copyWith({
    Offset? position,
    Offset? velocity,
    double? radius,
    bool? isActive,
    bool? isReturning,
  }) {
    return BallModel(
      position: position ?? this.position,
      velocity: velocity ?? this.velocity,
      radius: radius ?? this.radius,
      isActive: isActive ?? this.isActive,
      isReturning: isReturning ?? this.isReturning,
    );
  }
}
