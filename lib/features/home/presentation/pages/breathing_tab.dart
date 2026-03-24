import 'package:calmia_app/app/widgets/breathing_orb.dart';
import 'package:calmia_app/app/widgets/glass_card.dart';
import 'package:calmia_app/features/breathing/domain/constants/breathing_patterns.dart';
import 'package:calmia_app/features/stress_monitoring/presentation/providers/calmia_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BreathingTab extends ConsumerWidget {
  const BreathingTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(calmiaProvider);
    final controller = ref.read(calmiaProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        Text(
          'Guided Breathing',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 8),
        Text(
          'Choose a pattern and let the ring guide your rhythm.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
              ),
        ),
        const SizedBox(height: 24),
        GlassCard(
          child: Column(
            children: [
              BreathingOrb(
                isBreathing: state.isBreathing,
                phase: state.phase,
              ),
              const SizedBox(height: 18),
              Text(
                state.phaseLabel,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                state.isBreathing
                    ? '${state.phaseSecondsRemaining}s remaining in this phase'
                    : 'Tap start when you are ready to settle in.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: controller.toggleBreathing,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
                ),
                child: Text(state.isBreathing ? 'Stop Session' : 'Start Breathing'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Breathing patterns',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        ...List.generate(breathingPatterns.length, (index) {
          final pattern = breathingPatterns[index];
          final isSelected = index == state.selectedPatternIndex;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: GestureDetector(
              onTap: () => controller.setPattern(index),
              child: GlassCard(
                highlighted: isSelected,
                child: Row(
                  children: [
                    Icon(
                      isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            pattern.name,
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(pattern.description),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${pattern.fullCycleSeconds}s',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
