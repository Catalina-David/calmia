import 'package:calmia_app/app/widgets/glass_card.dart';
import 'package:flutter/material.dart';

class HeartRateCard extends StatelessWidget {
  const HeartRateCard({super.key, required this.heartRate});

  final int heartRate;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Heart Rate',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
              const Spacer(),
              const Text('❤', style: TextStyle(fontSize: 24)),
            ],
          ),
          const SizedBox(height: 28),
          Center(
            child: RichText(
              text: TextSpan(
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      color: const Color(0xFF1FB45B),
                      fontWeight: FontWeight.w800,
                    ),
                children: [
                  TextSpan(text: '$heartRate '),
                  TextSpan(
                    text: 'BPM',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: const Color(0xFF1FB45B),
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Center(
            child: Text(
              heartRate <= 75 ? 'Normal' : 'Elevated',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: const Color(0xFF1FB45B),
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
