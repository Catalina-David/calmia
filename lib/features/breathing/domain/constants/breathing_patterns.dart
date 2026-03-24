import 'package:calmia_app/features/breathing/domain/models/breathing_pattern.dart';

const List<BreathingPattern> breathingPatterns = [
  BreathingPattern(
    id: 'calm',
    name: '4-4-4 Calm',
    description: 'Gentle breathing for relaxation',
    inhaleSeconds: 4,
    holdSeconds: 4,
    exhaleSeconds: 4,
    vibrationPattern: 'gentle',
  ),
  BreathingPattern(
    id: 'box',
    name: '4-4-4-4 Box',
    description: 'Structured breathing for focus',
    inhaleSeconds: 4,
    holdSeconds: 4,
    exhaleSeconds: 4,
    extraHoldSeconds: 4,
    vibrationPattern: 'rhythmic',
  ),
  BreathingPattern(
    id: 'deep',
    name: '4-7-8 Deep',
    description: 'Deep breathing for stress relief',
    inhaleSeconds: 4,
    holdSeconds: 7,
    exhaleSeconds: 8,
    vibrationPattern: 'deep',
  ),
  BreathingPattern(
    id: 'energizing',
    name: '6-2-7 Energizing',
    description: 'Energizing breath for alertness',
    inhaleSeconds: 6,
    holdSeconds: 2,
    exhaleSeconds: 7,
    vibrationPattern: 'energizing',
  ),
];