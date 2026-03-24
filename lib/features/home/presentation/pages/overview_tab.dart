import 'package:calmia_app/app/widgets/engine_metric_row.dart';
import 'package:calmia_app/app/widgets/glass_card.dart';
import 'package:calmia_app/app/widgets/gradient_moment_card.dart';
import 'package:calmia_app/app/widgets/heart_rate_card.dart';
import 'package:calmia_app/app/widgets/metric_summary_card.dart';
import 'package:calmia_app/app/widgets/ring_status_card.dart';
import 'package:calmia_app/app/widgets/stress_card.dart';
import 'package:calmia_app/core/utils/formatters.dart';
import 'package:calmia_app/features/stress_monitoring/presentation/providers/calmia_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class OverviewTab extends ConsumerWidget {
  const OverviewTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(calmiaProvider);
    final controller = ref.read(calmiaProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        Text(
          'Find Your Calm',
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        Text(
          '"Breathe in, breathe out. We\'ll remind you when you forget."',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 28),
        LayoutBuilder(
          builder: (context, constraints) {
            final twoCols = constraints.maxWidth >= 700;
            return Wrap(
              spacing: 18,
              runSpacing: 18,
              children: [
                SizedBox(
                  width: twoCols
                      ? (constraints.maxWidth - 18) / 2
                      : constraints.maxWidth,
                  child: MetricSummaryCard(
                    value: '${state.sessionsToday}',
                    label: 'Sessions Today',
                  ),
                ),
                SizedBox(
                  width: twoCols
                      ? (constraints.maxWidth - 18) / 2
                      : constraints.maxWidth,
                  child: MetricSummaryCard(
                    value: formatCalmTime(state.calmMinutes),
                    label: 'Calm Time',
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 18),
        RingStatusCard(
          state: state,
          onConnectPressed: controller.connectOura,
          onRetryPressed: () =>
              controller.loadCurrentStress(isManualRefresh: true),
        ),
        const SizedBox(height: 18),
        if (state.hasStressData)
          LayoutBuilder(
            builder: (context, constraints) {
              final twoCols = constraints.maxWidth >= 700;
              return Wrap(
                spacing: 18,
                runSpacing: 18,
                children: [
                  SizedBox(
                    width: twoCols
                        ? (constraints.maxWidth - 18) / 2
                        : constraints.maxWidth,
                    child: StressCard(
                      stressLevel: state.stressLevel,
                      stressBand: state.stressBand,
                    ),
                  ),
                  SizedBox(
                    width: twoCols
                        ? (constraints.maxWidth - 18) / 2
                        : constraints.maxWidth,
                    child: HeartRateCard(heartRate: state.heartRate),
                  ),
                ],
              );
            },
          )
        else
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        state.isLoading ? 'Syncing Oura Data' : 'Connect Oura',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    if (state.isLoading)
                      const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  state.errorMessage ??
                      'Live heart rate, HRV, and stress recommendations will appear here after Oura is connected.',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    FilledButton(
                      onPressed: state.isLoading
                          ? null
                          : controller.connectOura,
                      child: const Text('Connect Oura'),
                    ),
                    OutlinedButton(
                      onPressed: state.isLoading
                          ? null
                          : () => controller.loadCurrentStress(
                              isManualRefresh: true,
                            ),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        const SizedBox(height: 18),
        if (state.hasStressData)
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Stress Analysis Engine',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    if (state.isRefreshing)
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2.2),
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final twoCols = constraints.maxWidth >= 680;
                    final itemWidth = twoCols
                        ? (constraints.maxWidth - 18) / 2
                        : constraints.maxWidth;
                    return Wrap(
                      spacing: 18,
                      runSpacing: 14,
                      children: [
                        SizedBox(
                          width: itemWidth,
                          child: EngineMetricRow(
                            label: 'HRV',
                            value: '${state.rmssd.toStringAsFixed(1)} ms',
                          ),
                        ),
                        SizedBox(
                          width: itemWidth,
                          child: EngineMetricRow(
                            label: 'Activity Score',
                            value: '${state.activityScore ?? 0}',
                          ),
                        ),
                        SizedBox(
                          width: itemWidth,
                          child: EngineMetricRow(
                            label: 'Baseline Heart Rate',
                            value:
                                '${state.baselineHeartRate.toStringAsFixed(1)} BPM',
                          ),
                        ),
                        SizedBox(
                          width: itemWidth,
                          child: EngineMetricRow(
                            label: 'Baseline HRV',
                            value:
                                '${state.baselineRmssd.toStringAsFixed(1)} ms',
                          ),
                        ),
                        SizedBox(
                          width: itemWidth,
                          child: EngineMetricRow(
                            label: 'Temperature Delta',
                            value:
                                '${(state.temperatureDelta ?? 0).toStringAsFixed(1)}°C',
                          ),
                        ),
                        SizedBox(
                          width: itemWidth,
                          child: EngineMetricRow(
                            label: 'Updated',
                            value: state.lastUpdated == null
                                ? 'Now'
                                : formatTimeOfDay(state.lastUpdated!),
                          ),
                        ),
                        SizedBox(
                          width: itemWidth,
                          child: EngineMetricRow(
                            label: 'Stable Until',
                            value: state.stressDisplayLockedUntil == null
                                ? 'Now'
                                : formatTimeOfDay(
                                    state.stressDisplayLockedUntil!,
                                  ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 18),
                Text(
                  'Explanation',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  state.stressExplanation,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Text(
                      'Confidence',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${(state.stressConfidence * 100).round()}%',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        const SizedBox(height: 18),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Reminders',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'Today: ${state.remindersToday}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                'Your ring will vibrate when stress levels are high',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () =>
                      ref.read(calmiaProvider.notifier).triggerReminder(),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text('Test Reminder'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        GradientMomentCard(
          title: state.showStrongBreathingSuggestion
              ? 'Breathe Now'
              : state.showGentleBreathingSuggestion
              ? 'Reset Gently'
              : 'Mindful Moment',
          message: state.breathingCallToAction,
        ),
      ],
    );
  }
}
