import 'package:calmia_app/app/widgets/glass_card.dart';
import 'package:calmia_app/features/stress_monitoring/presentation/providers/calmia_state.dart';
import 'package:flutter/material.dart';

class RingStatusCard extends StatelessWidget {
  const RingStatusCard({
    super.key,
    required this.state,
    required this.onConnectPressed,
    required this.onRetryPressed,
  });

  final CalmiaState state;
  final VoidCallback onConnectPressed;
  final VoidCallback onRetryPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusColor = state.isConnected
        ? const Color(0xFF1FB45B)
        : (state.errorMessage == null
              ? const Color(0xFFD19A1D)
              : Colors.redAccent);
    final statusLabel = state.isConnected
        ? 'Connected'
        : (state.errorMessage == null ? 'Not Connected' : 'Needs Attention');

    return GlassCard(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final stacked = constraints.maxWidth < 640;
          return Flex(
            direction: stacked ? Axis.vertical : Axis.horizontal,
            crossAxisAlignment: stacked
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: [
              if (stacked)
                _RingSummary(
                  state: state,
                  theme: theme,
                  onConnectPressed: onConnectPressed,
                  onRetryPressed: onRetryPressed,
                )
              else
                Expanded(
                  child: _RingSummary(
                    state: state,
                    theme: theme,
                    onConnectPressed: onConnectPressed,
                    onRetryPressed: onRetryPressed,
                  ),
                ),
              if (stacked) const SizedBox(height: 16) else const Spacer(),
              const SizedBox(width: 16, height: 16),
              Column(
                crossAxisAlignment: stacked
                    ? CrossAxisAlignment.start
                    : CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      statusLabel,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (state.isConnected)
                    Text(
                      '${state.batteryLevel}%',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: const Color(0xFF1FB45B),
                        fontWeight: FontWeight.w800,
                      ),
                    )
                  else
                    SizedBox(
                      width: 160,
                      child: OutlinedButton(
                        onPressed: state.isLoading ? null : onConnectPressed,
                        child: const Text('Connect Oura'),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _RingSummary extends StatelessWidget {
  const _RingSummary({
    required this.state,
    required this.theme,
    required this.onConnectPressed,
    required this.onRetryPressed,
  });

  final CalmiaState state;
  final ThemeData theme;
  final VoidCallback onConnectPressed;
  final VoidCallback onRetryPressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 110,
          height: 110,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.55),
            shape: BoxShape.circle,
          ),
          child: Padding(
            padding: const EdgeInsets.all(5),
            child: ClipOval(
              child: Image.asset(
                'android/assets/calmia_ring.jpg',
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
        const SizedBox(width: 18),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Calmia Ring',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Battery',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  AnimatedStatusDot(isConnected: state.isConnected),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _statusText(),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
              if (state.errorMessage != null) ...[
                const SizedBox(height: 12),
                Text(
                  state.errorMessage!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.redAccent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              if (!state.isConnected) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    FilledButton(
                      onPressed: state.isLoading ? null : onConnectPressed,
                      child: const Text('Connect Oura'),
                    ),
                    OutlinedButton(
                      onPressed: state.isLoading ? null : onRetryPressed,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  String _statusText() {
    if (state.isLoading) {
      return 'Checking your Oura connection and loading live stress data.';
    }

    if (state.isConnected) {
      return 'Monitoring your stress levels and heart rate.';
    }

    if (state.errorMessage != null) {
      return 'Calmia could not sync with the backend. Retry or reconnect Oura.';
    }

    return 'Connect Oura to sync live heart rate, HRV, and stress guidance.';
  }
}

class AnimatedStatusDot extends StatefulWidget {
  const AnimatedStatusDot({super.key, required this.isConnected});

  final bool isConnected;

  @override
  State<AnimatedStatusDot> createState() => _AnimatedStatusDotState();
}

class _AnimatedStatusDotState extends State<AnimatedStatusDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _pulse = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.isConnected
        ? const Color(0xFF5DD17A)
        : Colors.redAccent;

    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, child) {
        final scale = 0.82 + (_pulse.value * 0.36);
        final glowOpacity = 0.18 + (_pulse.value * 0.22);

        return SizedBox(
          width: 18,
          height: 18,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Transform.scale(
                scale: scale,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: glowOpacity),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
            ],
          ),
        );
      },
    );
  }
}
