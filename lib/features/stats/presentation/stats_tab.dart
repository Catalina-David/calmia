import 'package:calmia_app/app/widgets/glass_card.dart';
import 'package:calmia_app/app/widgets/gradient_moment_card.dart';
import 'package:calmia_app/app/widgets/metric_summary_card.dart';
import 'package:calmia_app/app/widgets/mini_bar_chart.dart';
import 'package:calmia_app/features/stress_monitoring/presentation/providers/calmia_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class StatsTab extends ConsumerWidget {
  const StatsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(calmiaProvider);
    final averageStress = state.weeklyStress.reduce((a, b) => a + b) / state.weeklyStress.length;
    final averageHeart = state.weeklyHeartRate.reduce((a, b) => a + b) / state.weeklyHeartRate.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        Text(
          'Your Stats',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, constraints) {
            final twoCols = constraints.maxWidth >= 700;
            return Wrap(
              spacing: 18,
              runSpacing: 18,
              children: [
                SizedBox(
                  width: twoCols ? (constraints.maxWidth - 18) / 2 : constraints.maxWidth,
                  child: MetricSummaryCard(
                    value: '${averageStress.round()}%',
                    label: 'Average Stress',
                  ),
                ),
                SizedBox(
                  width: twoCols ? (constraints.maxWidth - 18) / 2 : constraints.maxWidth,
                  child: MetricSummaryCard(
                    value: '${averageHeart.round()} BPM',
                    label: 'Average Heart Rate',
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 18),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Weekly stress trend',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 18),
              MiniBarChart(
                values: state.weeklyStress.map((e) => e.toDouble()).toList(),
                maxValue: 100,
                labelBuilder: (index) => ['M', 'T', 'W', 'T', 'F', 'S', 'S'][index],
                barColor: const Color(0xFF0D85B5),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Weekly heart rate trend',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 18),
              MiniBarChart(
                values: state.weeklyHeartRate.map((e) => e.toDouble()).toList(),
                maxValue: 100,
                labelBuilder: (index) => ['M', 'T', 'W', 'T', 'F', 'S', 'S'][index],
                barColor: const Color(0xFF2EBE62),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        GradientMomentCard(
          title: 'Insight',
          message: 'You felt calmer toward the end of the week. Evening breathing sessions seem to help most.',
        ),
      ],
    );
  }
}
