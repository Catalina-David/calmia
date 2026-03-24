import 'package:calmia_app/features/breathing/domain/models/breathing_phase.dart';
import 'package:flutter/material.dart';

class BreathingOrb extends StatefulWidget {
  const BreathingOrb({super.key, required this.isBreathing, required this.phase});

  final bool isBreathing;
  final BreathingPhase phase;

  @override
  State<BreathingOrb> createState() => _BreathingOrbState();
}

class _BreathingOrbState extends State<BreathingOrb>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
      lowerBound: 0.86,
      upperBound: 1.06,
    );
    if (widget.isBreathing) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant BreathingOrb oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isBreathing && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!widget.isBreathing && _controller.isAnimating) {
      _controller.stop();
      _controller.animateTo(0.92, duration: const Duration(milliseconds: 400));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 240,
      height: 240,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final scale = widget.isBreathing ? _controller.value : 0.92;
          return Stack(
            alignment: Alignment.center,
            children: [
              for (final ringScale in [1.0, 1.28, 1.56])
                Transform.scale(
                  scale: widget.isBreathing ? scale * ringScale : ringScale * 0.9,
                  child: Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF7CC3D7).withValues(
                        alpha: widget.isBreathing ? 0.13 : 0.08,
                      ),
                    ),
                  ),
                ),
              Transform.scale(
                scale: scale,
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFFAEE8F2),
                        Color(0xFF4AA1C0),
                        Color(0xFF0D85B5),
                      ],
                    ),
                  ),
                  child: Icon(
                    widget.phase == BreathingPhase.exhale
                        ? Icons.air_rounded
                        : widget.phase == BreathingPhase.hold
                        ? Icons.pause_circle_filled_rounded
                        : Icons.self_improvement_rounded,
                    color: Colors.white,
                    size: 46,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
