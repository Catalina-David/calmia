import 'package:calmia_app/features/breathing/domain/constants/breathing_patterns.dart';
import 'package:calmia_app/features/breathing/domain/models/breathing_pattern.dart';
import 'package:calmia_app/features/breathing/domain/models/breathing_phase.dart';
import 'package:calmia_app/features/stress_monitoring/domain/models/stress_band.dart';

class CalmiaState {
  const CalmiaState({
    this.stressLevel = 0,
    this.heartRate = 0,
    this.rmssd = 0,
    this.motionLevel = 0,
    this.baselineHeartRate = 0,
    this.baselineRmssd = 0,
    this.stressBand = StressBand.calm,
    this.stressExplanation = 'Connect Oura to start syncing live stress data.',
    this.stressConfidence = 0,
    this.isConnected = false,
    this.batteryLevel = 78,
    this.isBreathing = false,
    this.phase = BreathingPhase.idle,
    this.phaseLabel = 'Ready',
    this.phaseSecondsRemaining = 0,
    this.sessionsToday = 12,
    this.calmMinutes = 192,
    this.remindersToday = 0,
    this.notificationsEnabled = true,
    this.hapticsEnabled = true,
    this.darkMode = false,
    this.selectedPatternIndex = 0,
    this.isLoading = true,
    this.isRefreshing = false,
    this.hasStressData = false,
    this.errorMessage,
    this.lastUpdated,
    this.latestApiTimestamp,
    this.stressDisplayLockedUntil,
    this.activityScore,
    this.temperatureDelta,
    this.backendRecommendation,
    this.weeklyStress = const [46, 54, 49, 57, 51, 47, 44],
    this.weeklyHeartRate = const [73, 76, 71, 74, 68, 70, 69],
  });

  final double stressLevel;
  final int heartRate;
  final double rmssd;
  final double motionLevel;
  final double baselineHeartRate;
  final double baselineRmssd;
  final StressBand stressBand;
  final String stressExplanation;
  final double stressConfidence;
  final bool isConnected;
  final int batteryLevel;
  final bool isBreathing;
  final BreathingPhase phase;
  final String phaseLabel;
  final int phaseSecondsRemaining;
  final int sessionsToday;
  final int calmMinutes;
  final int remindersToday;
  final bool notificationsEnabled;
  final bool hapticsEnabled;
  final bool darkMode;
  final int selectedPatternIndex;
  final bool isLoading;
  final bool isRefreshing;
  final bool hasStressData;
  final String? errorMessage;
  final DateTime? lastUpdated;
  final DateTime? latestApiTimestamp;
  final DateTime? stressDisplayLockedUntil;
  final int? activityScore;
  final double? temperatureDelta;
  final String? backendRecommendation;
  final List<int> weeklyStress;
  final List<int> weeklyHeartRate;

  BreathingPattern get selectedPattern =>
      breathingPatterns[selectedPatternIndex];

  bool get showStrongBreathingSuggestion => stressBand == StressBand.high;

  bool get showGentleBreathingSuggestion => stressBand == StressBand.moderate;

  String get breathingCallToAction {
    if (!hasStressData) {
      return 'Connect Oura to unlock personalized breathing guidance.';
    }

    if (backendRecommendation != null &&
        backendRecommendation!.trim().isNotEmpty) {
      return backendRecommendation!;
    }

    switch (stressBand) {
      case StressBand.high:
        return 'Stress is elevated. Start a breathing session now.';
      case StressBand.moderate:
        return 'A short breathing reset could help you settle.';
      case StressBand.calm:
        return 'You are stable right now. Keep your rhythm steady.';
    }
  }

  CalmiaState copyWith({
    double? stressLevel,
    int? heartRate,
    double? rmssd,
    double? motionLevel,
    double? baselineHeartRate,
    double? baselineRmssd,
    StressBand? stressBand,
    String? stressExplanation,
    double? stressConfidence,
    bool? isConnected,
    int? batteryLevel,
    bool? isBreathing,
    BreathingPhase? phase,
    String? phaseLabel,
    int? phaseSecondsRemaining,
    int? sessionsToday,
    int? calmMinutes,
    int? remindersToday,
    bool? notificationsEnabled,
    bool? hapticsEnabled,
    bool? darkMode,
    int? selectedPatternIndex,
    bool? isLoading,
    bool? isRefreshing,
    bool? hasStressData,
    Object? errorMessage = _sentinel,
    Object? lastUpdated = _sentinel,
    Object? latestApiTimestamp = _sentinel,
    Object? stressDisplayLockedUntil = _sentinel,
    Object? activityScore = _sentinel,
    Object? temperatureDelta = _sentinel,
    Object? backendRecommendation = _sentinel,
    List<int>? weeklyStress,
    List<int>? weeklyHeartRate,
  }) {
    return CalmiaState(
      stressLevel: stressLevel ?? this.stressLevel,
      heartRate: heartRate ?? this.heartRate,
      rmssd: rmssd ?? this.rmssd,
      motionLevel: motionLevel ?? this.motionLevel,
      baselineHeartRate: baselineHeartRate ?? this.baselineHeartRate,
      baselineRmssd: baselineRmssd ?? this.baselineRmssd,
      stressBand: stressBand ?? this.stressBand,
      stressExplanation: stressExplanation ?? this.stressExplanation,
      stressConfidence: stressConfidence ?? this.stressConfidence,
      isConnected: isConnected ?? this.isConnected,
      batteryLevel: batteryLevel ?? this.batteryLevel,
      isBreathing: isBreathing ?? this.isBreathing,
      phase: phase ?? this.phase,
      phaseLabel: phaseLabel ?? this.phaseLabel,
      phaseSecondsRemaining:
          phaseSecondsRemaining ?? this.phaseSecondsRemaining,
      sessionsToday: sessionsToday ?? this.sessionsToday,
      calmMinutes: calmMinutes ?? this.calmMinutes,
      remindersToday: remindersToday ?? this.remindersToday,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      darkMode: darkMode ?? this.darkMode,
      selectedPatternIndex: selectedPatternIndex ?? this.selectedPatternIndex,
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      hasStressData: hasStressData ?? this.hasStressData,
      errorMessage: identical(errorMessage, _sentinel)
          ? this.errorMessage
          : errorMessage as String?,
      lastUpdated: identical(lastUpdated, _sentinel)
          ? this.lastUpdated
          : lastUpdated as DateTime?,
      latestApiTimestamp: identical(latestApiTimestamp, _sentinel)
          ? this.latestApiTimestamp
          : latestApiTimestamp as DateTime?,
      stressDisplayLockedUntil: identical(stressDisplayLockedUntil, _sentinel)
          ? this.stressDisplayLockedUntil
          : stressDisplayLockedUntil as DateTime?,
      activityScore: identical(activityScore, _sentinel)
          ? this.activityScore
          : activityScore as int?,
      temperatureDelta: identical(temperatureDelta, _sentinel)
          ? this.temperatureDelta
          : temperatureDelta as double?,
      backendRecommendation: identical(backendRecommendation, _sentinel)
          ? this.backendRecommendation
          : backendRecommendation as String?,
      weeklyStress: weeklyStress ?? this.weeklyStress,
      weeklyHeartRate: weeklyHeartRate ?? this.weeklyHeartRate,
    );
  }
}

const Object _sentinel = Object();
