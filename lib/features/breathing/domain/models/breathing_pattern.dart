class BreathingPattern {
  const BreathingPattern({
    required this.id,
    required this.name,
    required this.description,
    required this.inhaleSeconds,
    required this.holdSeconds,
    required this.exhaleSeconds,
    required this.vibrationPattern,
    this.extraHoldSeconds = 0,
  });

  final String id;
  final String name;
  final String description;
  final int inhaleSeconds;
  final int holdSeconds;
  final int exhaleSeconds;
  final int extraHoldSeconds;
  final String vibrationPattern;

  int get fullCycleSeconds =>
      inhaleSeconds + holdSeconds + exhaleSeconds + extraHoldSeconds;
}
 