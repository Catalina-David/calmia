import 'package:calmia_app/app/widgets/glass_card.dart';
import 'package:calmia_app/features/stress_monitoring/domain/models/stress_band.dart';
import 'package:flutter/material.dart';

class StressCard extends StatelessWidget {
  const StressCard({
    super.key,
    required this.stressLevel,
    required this.stressBand,
  });

  final double stressLevel;
  final StressBand stressBand;

  @override
  Widget build(BuildContext context) {
    final stressColor = switch (stressBand) {
      StressBand.calm => const Color(0xFF1FB45B),
      StressBand.moderate => const Color(0xFFD19A1D),
      StressBand.high => const Color(0xFFE15554),
    };
    final bandLabel = switch (stressBand) {
      StressBand.calm => 'Calm',
      StressBand.moderate => 'Moderate',
      StressBand.high => 'High',
    };

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Stress Level',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(width: 16),
              Text(
                '${stressLevel.round()}%',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      color: stressColor,
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: stressColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              bandLabel,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: stressColor,
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ),
          const SizedBox(height: 24),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              minHeight: 18,
              value: stressLevel / 100,
              backgroundColor: const Color(0xFF8BD3E4),
              valueColor: AlwaysStoppedAnimation(stressColor),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text('Calm'),
              Text('Moderate'),
              Text('Stressed'),
            ],
          ),
        ],
      ),
    );
  }
}
