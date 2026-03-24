import 'package:calmia_app/app/widgets/calmia_logo_mark.dart';
import 'package:calmia_app/app/widgets/nav_tab_chip.dart';
import 'package:calmia_app/features/home/domain/models/app_tab.dart';
import 'package:calmia_app/features/home/presentation/pages/breathing_tab.dart';
import 'package:calmia_app/features/home/presentation/pages/overview_tab.dart';
import 'package:calmia_app/features/settings/presentation/settings_tab.dart';
import 'package:calmia_app/features/stats/presentation/stats_tab.dart';
import 'package:calmia_app/features/stress_monitoring/presentation/providers/calmia_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CalmiaHomePage extends StatefulWidget {
  const CalmiaHomePage({super.key});

  @override
  State<CalmiaHomePage> createState() => _CalmiaHomePageState();
}

class _CalmiaHomePageState extends State<CalmiaHomePage> {
  AppTab activeTab = AppTab.overview;
  late final _CalmiaLifecycleObserver _lifecycleObserver;

  @override
  void initState() {
    super.initState();
    _lifecycleObserver = _CalmiaLifecycleObserver(
      onResumed: () {
        final container = ProviderScope.containerOf(context, listen: false);
        container.read(calmiaProvider.notifier).onAppResumed();
      },
    );
    WidgetsBinding.instance.addObserver(_lifecycleObserver);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(_lifecycleObserver);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? const [
                    Color(0xFF0D2731),
                    Color(0xFF174A5C),
                    Color(0xFF236C86),
                  ]
                : const [
                    Color(0xFFD8F0F2),
                    Color(0xFFB7E0E7),
                    Color(0xFF7CC3D7),
                  ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  children: [
                    const CalmiaLogoMark(size: 46),
                    const SizedBox(width: 12),
                    Text(
                      'Calmia',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    Consumer(
                      builder: (context, ref, _) {
                        final darkMode = ref.watch(
                          calmiaProvider.select((s) => s.darkMode),
                        );
                        return IconButton(
                          tooltip: 'Toggle theme',
                          onPressed: () => ref
                              .read(calmiaProvider.notifier)
                              .toggleDarkMode(!darkMode),
                          icon: Icon(
                            darkMode
                                ? Icons.light_mode_rounded
                                : Icons.dark_mode_rounded,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      NavTabChip(
                        active: activeTab == AppTab.overview,
                        icon: Icons.bar_chart_rounded,
                        label: 'Overview',
                        onTap: () =>
                            setState(() => activeTab = AppTab.overview),
                      ),
                      NavTabChip(
                        active: activeTab == AppTab.breathe,
                        icon: Icons.air_rounded,
                        label: 'Breathe',
                        onTap: () => setState(() => activeTab = AppTab.breathe),
                      ),
                      NavTabChip(
                        active: activeTab == AppTab.stats,
                        icon: Icons.show_chart_rounded,
                        label: 'Stats',
                        onTap: () => setState(() => activeTab = AppTab.stats),
                      ),
                      NavTabChip(
                        active: activeTab == AppTab.settings,
                        icon: Icons.settings,
                        label: 'Settings',
                        onTap: () =>
                            setState(() => activeTab = AppTab.settings),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 980),
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                      children: [
                        if (activeTab == AppTab.overview) const OverviewTab(),
                        if (activeTab == AppTab.breathe) const BreathingTab(),
                        if (activeTab == AppTab.stats) const StatsTab(),
                        if (activeTab == AppTab.settings) const SettingsTab(),
                        const SizedBox(height: 24),
                        Text(
                          '© 2026 Calmia. Breathe mindfully, live peacefully.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.primary.withValues(
                              alpha: 0.85,
                            ),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CalmiaLifecycleObserver extends WidgetsBindingObserver {
  _CalmiaLifecycleObserver({required this.onResumed});

  final VoidCallback onResumed;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      onResumed();
    }
  }
}
