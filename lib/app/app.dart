import 'package:calmia_app/app/theme/theme.dart';
import 'package:calmia_app/features/home/presentation/pages/calmia_home_page.dart';
import 'package:calmia_app/features/stress_monitoring/presentation/providers/calmia_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CalmiaApp extends ConsumerWidget {
  const CalmiaApp({super.key});
//ConsumerWidget este un widget Riverpod care poate citi provideri.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(calmiaProvider);
// Aici widgetul „ascultă” starea globală.
// De fiecare dată când CalmiaState se schimbă, CalmiaApp se reconstruiește.
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Calmia',
      themeMode: state.darkMode ? ThemeMode.dark : ThemeMode.light,
      theme: buildCalmiaTheme(Brightness.light),
      darkTheme: buildCalmiaTheme(Brightness.dark),
      home: const CalmiaHomePage(),
    );
  }
}
