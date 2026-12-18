import 'package:flutter/material.dart';

enum BrickType {
  normal,
  bomb,
  laserRow,
  laserCol,
  extraBall,
}

class BrickModel {
  final int col;
  final int row;
  int hp;
  final int maxHp;
  final BrickType type;
  bool isDestroyed;

  BrickModel({
    required this.col,
    required this.row,
    required this.hp,
    int? maxHp,
    this.type = BrickType.normal,
    this.isDestroyed = false,
  }) : maxHp = maxHp ?? hp;

  Color get color {
    switch (type) {
      case BrickType.bomb:
        return const Color(0xFFFF3B30); // Bright Red
      case BrickType.laserRow:
      case BrickType.laserCol:
        return const Color(0xFFFF9500); // Orange / Laser Gold
      case BrickType.extraBall:
        return const Color(0xFF34C759); // Bright Green
      case BrickType.normal:
      default:
        if (hp > 50) return const Color(0xFFAF52DE); // Purple
        if (hp > 30) return const Color(0xFF007AFF); // Electric Blue
        if (hp > 15) return const Color(0xFFFFCC00); // Yellow
        if (hp > 5) return const Color(0xFF5AC8FA);  // Cyan
        return const Color(0xFF34C759);            // Green
    }
  }

  Map<String, dynamic> toJson() => {
        'col': col,
        'row': row,
        'hp': hp,
        'maxHp': maxHp,
        'type': type.index,
      };

  factory BrickModel.fromJson(Map<String, dynamic> json) => BrickModel(
        col: json['col'] as int,
        row: json['row'] as int,
        hp: json['hp'] as int,
        maxHp: json['maxHp'] as int,
        type: BrickType.values[json['type'] as int],
      );
}
