import 'package:calmia_app/app/widgets/glass_card.dart';
import 'package:calmia_app/features/stress_monitoring/presentation/providers/calmia_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SettingsTab extends ConsumerWidget {
  const SettingsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(calmiaProvider);
    final controller = ref.read(calmiaProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        Text(
          'Settings',
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 20),
        GlassCard(
          child: Column(
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Notifications'),
                subtitle: const Text(
                  'Get a gentle reminder when stress rises.',
                ),
                value: state.notificationsEnabled,
                onChanged: controller.toggleNotifications,
              ),
              const Divider(),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Haptics'),
                subtitle: const Text(
                  'Use subtle haptic guidance during breathing.',
                ),
                value: state.hapticsEnabled,
                onChanged: controller.toggleHaptics,
              ),
              const Divider(),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Dark mode'),
                subtitle: const Text(
                  'Switch to a deeper, evening-friendly palette.',
                ),
                value: state.darkMode,
                onChanged: controller.toggleDarkMode,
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
                'About your ring',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Calmia Ring tracks stress patterns and heart rate, then encourages better breathing in the moments you need it most.',
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Icon(
                    Icons.bluetooth_connected_rounded,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    state.isConnected ? 'Oura connected' : 'Oura disconnected',
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(
                    Icons.battery_5_bar_rounded,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Text('Battery ${state.batteryLevel}%'),
                ],
              ),
              if (!state.isConnected) ...[
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: state.isLoading ? null : controller.connectOura,
                  child: const Text('Connect Oura'),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
