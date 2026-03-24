import 'package:flutter/material.dart';

class CalmiaLogoMark extends StatelessWidget {
  const CalmiaLogoMark({super.key, this.size = 50});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Color(0xFF74C4E0),
      ),
      child: Center(
        child: Icon(Icons.spa_rounded, size: size * 0.58, color: Colors.white),
      ),
    );
  }
}
