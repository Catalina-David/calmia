import 'dart:async';
import 'dart:math';

import 'package:calmia_app/core/network/api_client.dart';
import 'package:calmia_app/features/breathing/domain/models/breathing_phase.dart';
import 'package:calmia_app/features/stress_monitoring/domain/models/current_stress_state.dart';
import 'package:calmia_app/features/stress_monitoring/domain/models/stress_band.dart';
import 'package:calmia_app/features/stress_monitoring/domain/repositories/stress_repository.dart';
import 'package:calmia_app/features/stress_monitoring/presentation/providers/calmia_state.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class CalmiaController extends StateNotifier<CalmiaState> {
  static const Duration _backendRefreshInterval = Duration(minutes: 5);
  static const Duration _stressDisplayLockDuration = Duration(minutes: 15);
  static const Duration _stressSampleWindowDuration = Duration(minutes: 45);

  CalmiaController({
    required StressRepository stressRepository,
    required ApiClient apiClient,
  }) : _stressRepository = stressRepository,
       _apiClient = apiClient,
       super(const CalmiaState()) {
    _loadPreferences();
    _startBackgroundRefresh();
    unawaited(loadCurrentStress());
  }

  final StressRepository _stressRepository;
  final ApiClient _apiClient;
  Timer? _refreshTimer;
  Timer? _breathingTimer;
  int _sequenceStep = 0;
  int _remainingStepSeconds = 0;
  final List<CurrentStressState> _recentStressSamples = [];

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    state = state.copyWith(
      darkMode: prefs.getBool('darkMode') ?? false,
      hapticsEnabled: prefs.getBool('hapticsEnabled') ?? true,
      notificationsEnabled: prefs.getBool('notificationsEnabled') ?? true,
      sessionsToday: prefs.getInt('sessionsToday') ?? state.sessionsToday,
      calmMinutes: prefs.getInt('calmMinutes') ?? state.calmMinutes,
    );
  }

  Future<void> _savePreferences() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('darkMode', state.darkMode);
    await prefs.setBool('hapticsEnabled', state.hapticsEnabled);
    await prefs.setBool('notificationsEnabled', state.notificationsEnabled);
    await prefs.setInt('sessionsToday', state.sessionsToday);
    await prefs.setInt('calmMinutes', state.calmMinutes);
  }

  Future<void> loadCurrentStress({bool isManualRefresh = false}) async {
    if (state.isLoading || state.isRefreshing) {
      return;
    }

    state = state.copyWith(
      isLoading: !state.hasStressData,
      isRefreshing: isManualRefresh,
      errorMessage: null,
    );

    try {
      final currentStress = await _stressRepository.getCurrentStress();
      _applyCurrentStress(currentStress);
    } on ApiException catch (error) {
      state = state.copyWith(
        isLoading: false,
        isRefreshing: false,
        isConnected: false,
        hasStressData: false,
        stressExplanation:
            'Backend sync is unavailable until the connection is restored.',
        errorMessage: error.message,
      );
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        isRefreshing: false,
        isConnected: false,
        hasStressData: false,
        stressExplanation:
            'Something went wrong while loading live stress data.',
        errorMessage: 'Could not load your current stress state.',
      );
    }
  }

  Future<void> connectOura() async {
    final opened = await launchUrl(
      _apiClient.resolve('/auth/oura/start'),
      mode: LaunchMode.externalApplication,
    );

    if (!opened) {
      state = state.copyWith(
        errorMessage: 'Could not open the Oura sign-in flow.',
      );
    }
  }

  Future<void> onAppResumed() async {
    await loadCurrentStress(isManualRefresh: state.hasStressData);
  }

  void _startBackgroundRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(_backendRefreshInterval, (_) {
      if (state.isBreathing || state.isLoading || state.isRefreshing) {
        return;
      }

      unawaited(loadCurrentStress());
    });
  }

  void setPattern(int index) {
    state = state.copyWith(selectedPatternIndex: index);
  }

  void toggleDarkMode(bool value) {
    state = state.copyWith(darkMode: value);
    _savePreferences();
  }

  void toggleHaptics(bool value) {
    state = state.copyWith(hapticsEnabled: value);
    _savePreferences();
  }

  void toggleNotifications(bool value) {
    state = state.copyWith(notificationsEnabled: value);
    _savePreferences();
  }

  void triggerReminder() {
    state = state.copyWith(remindersToday: state.remindersToday + 1);
    _performHaptic('rhythmic');
  }

  void toggleBreathing() {
    state.isBreathing ? stopBreathing() : startBreathing();
  }

  void startBreathing() {
    _breathingTimer?.cancel();
    _sequenceStep = 0;
    _startCurrentPhase(resetSession: true);
    _breathingTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _tickBreathing();
    });
  }

  void _startCurrentPhase({bool resetSession = false}) {
    final pattern = state.selectedPattern;
    final sequence = <Map<String, dynamic>>[
      {
        'phase': BreathingPhase.inhale,
        'seconds': pattern.inhaleSeconds,
        'label': 'Inhale',
      },
      {
        'phase': BreathingPhase.hold,
        'seconds': pattern.holdSeconds,
        'label': 'Hold',
      },
      {
        'phase': BreathingPhase.exhale,
        'seconds': pattern.exhaleSeconds,
        'label': 'Exhale',
      },
      if (pattern.extraHoldSeconds > 0)
        {
          'phase': BreathingPhase.hold,
          'seconds': pattern.extraHoldSeconds,
          'label': 'Hold',
        },
    ];

    final current = sequence[_sequenceStep % sequence.length];
    _remainingStepSeconds = current['seconds'] as int;

    state = state.copyWith(
      isBreathing: true,
      phase: current['phase'] as BreathingPhase,
      phaseLabel: current['label'] as String,
      phaseSecondsRemaining: _remainingStepSeconds,
      sessionsToday: resetSession
          ? state.sessionsToday + 1
          : state.sessionsToday,
    );

    _performHaptic(pattern.vibrationPattern);
    _savePreferences();
  }

  void _tickBreathing() {
    final sequenceLength = state.selectedPattern.extraHoldSeconds > 0 ? 4 : 3;
    _remainingStepSeconds -= 1;

    state = state.copyWith(
      calmMinutes:
          state.calmMinutes + (_remainingStepSeconds % 60 == 0 ? 1 : 0),
      phaseSecondsRemaining: max(0, _remainingStepSeconds).toInt(),
    );

    if (_remainingStepSeconds <= 0) {
      _sequenceStep = (_sequenceStep + 1) % sequenceLength;
      _startCurrentPhase();
    }
  }

  Future<void> _performHaptic(String pattern) async {
    if (!state.hapticsEnabled) return;

    switch (pattern) {
      case 'gentle':
        await HapticFeedback.lightImpact();
        break;
      case 'rhythmic':
        await HapticFeedback.mediumImpact();
        break;
      case 'deep':
        await HapticFeedback.heavyImpact();
        break;
      case 'energizing':
        await HapticFeedback.selectionClick();
        await Future<void>.delayed(const Duration(milliseconds: 80));
        await HapticFeedback.selectionClick();
        break;
    }
  }

  Future<void> stopBreathing() async {
    _breathingTimer?.cancel();
    state = state.copyWith(
      isBreathing: false,
      phase: BreathingPhase.idle,
      phaseLabel: 'Ready',
      phaseSecondsRemaining: 0,
    );
    await loadCurrentStress(isManualRefresh: true);
  }

  void _applyCurrentStress(CurrentStressState currentStress) {
    if (!currentStress.connected) {
      state = state.copyWith(
        isLoading: false,
        isRefreshing: false,
        isConnected: false,
        hasStressData: false,
        errorMessage: null,
        stressExplanation:
            'Connect Oura to sync live heart rate and stress signals.',
        backendRecommendation: null,
        lastUpdated: null,
        latestApiTimestamp: null,
        stressDisplayLockedUntil: null,
        activityScore: currentStress.activityScore,
        temperatureDelta: currentStress.temperatureDelta,
      );
      return;
    }

    final sample = _normalizeStressSample(currentStress);
    final now = DateTime.now();
    _recentStressSamples
      ..removeWhere(
        (item) =>
            item.timestamp == null ||
            item.timestamp!.isBefore(now.subtract(_stressSampleWindowDuration)),
      )
      ..add(sample);

    final displayStress = _buildDisplayStressSnapshot(_recentStressSamples);
    final shouldRefreshDisplay =
        !state.hasStressData ||
        state.stressDisplayLockedUntil == null ||
        !now.isBefore(state.stressDisplayLockedUntil!) ||
        _shouldEscalateDisplay(displayStress);

    if (!shouldRefreshDisplay) {
      state = state.copyWith(
        isLoading: false,
        isRefreshing: false,
        isConnected: true,
        errorMessage: null,
        latestApiTimestamp: sample.timestamp,
      );
      return;
    }

    final nextStressLevel = (displayStress.stressScore ?? state.stressLevel)
        .clamp(0, 100)
        .toDouble();
    final nextHeartRate = displayStress.heartRate ?? state.heartRate;
    final nextHrv = displayStress.hrv ?? state.rmssd;
    final nextBaselineHeartRate =
        displayStress.baselineHeartRate ?? state.baselineHeartRate;
    final nextBaselineHrv = displayStress.baselineHrv ?? state.baselineRmssd;
    final nextTimestamp = displayStress.timestamp ?? now;
    final nextRecommendation = displayStress.recommendation?.trim();

    state = state.copyWith(
      isLoading: false,
      isRefreshing: false,
      hasStressData: true,
      isConnected: true,
      errorMessage: null,
      heartRate: nextHeartRate,
      rmssd: nextHrv,
      stressLevel: nextStressLevel,
      stressBand: currentStress.stressBand,
      stressExplanation: _buildStressExplanation(
        stressBand: currentStress.stressBand,
        recommendation: nextRecommendation,
      ),
      stressConfidence: _confidenceForBand(currentStress.stressBand),
      baselineHeartRate: nextBaselineHeartRate,
      baselineRmssd: nextBaselineHrv,
      motionLevel: _motionLevelFromActivity(currentStress.activityScore),
      backendRecommendation:
          (nextRecommendation != null && nextRecommendation.isNotEmpty)
          ? nextRecommendation
          : null,
      lastUpdated: nextTimestamp,
      latestApiTimestamp: sample.timestamp,
      stressDisplayLockedUntil: now.add(_stressDisplayLockDuration),
      activityScore: displayStress.activityScore?.round(),
      temperatureDelta: displayStress.temperatureDelta,
      weeklyStress: _rollSeries(state.weeklyStress, nextStressLevel.round()),
      weeklyHeartRate: _rollSeries(state.weeklyHeartRate, nextHeartRate),
    );
  }

  CurrentStressState _normalizeStressSample(CurrentStressState currentStress) {
    return CurrentStressState(
      connected: currentStress.connected,
      heartRate: currentStress.heartRate,
      hrv: currentStress.hrv,
      activityScore: currentStress.activityScore,
      temperatureDelta: currentStress.temperatureDelta,
      baselineHeartRate: currentStress.baselineHeartRate,
      baselineHrv: currentStress.baselineHrv,
      stressScore: currentStress.stressScore,
      stressBand: currentStress.stressBand,
      recommendation: currentStress.recommendation,
      timestamp: currentStress.timestamp ?? DateTime.now(),
    );
  }

  CurrentStressState _buildDisplayStressSnapshot(
    List<CurrentStressState> samples,
  ) {
    final latestSample = samples.last;
    final averageStressScore = _averageDouble(
      samples.map((item) => item.stressScore),
    );
    final stressBand = _stressBandFromScore(
      averageStressScore ?? latestSample.stressScore ?? 0,
    );

    return CurrentStressState(
      connected: true,
      heartRate: _averageInt(samples.map((item) => item.heartRate)),
      hrv: _averageDouble(samples.map((item) => item.hrv)),
      activityScore: _averageInt(samples.map((item) => item.activityScore)),
      temperatureDelta: _averageDouble(
        samples.map((item) => item.temperatureDelta),
      ),
      baselineHeartRate: _averageDouble(
        samples.map((item) => item.baselineHeartRate),
      ),
      baselineHrv: _averageDouble(samples.map((item) => item.baselineHrv)),
      stressScore: averageStressScore,
      stressBand: stressBand,
      recommendation: latestSample.recommendation,
      timestamp: latestSample.timestamp,
    );
  }

  bool _shouldEscalateDisplay(CurrentStressState nextStress) {
    final currentBandRank = _stressBandRank(state.stressBand);
    final nextBandRank = _stressBandRank(nextStress.stressBand);
    final nextScore = nextStress.stressScore ?? state.stressLevel;
    return nextBandRank > currentBandRank &&
        (nextScore - state.stressLevel) >= 12;
  }

  int _stressBandRank(StressBand band) {
    switch (band) {
      case StressBand.calm:
        return 0;
      case StressBand.moderate:
        return 1;
      case StressBand.high:
        return 2;
    }
  }

  StressBand _stressBandFromScore(double score) {
    if (score < 35) return StressBand.calm;
    if (score < 65) return StressBand.moderate;
    return StressBand.high;
  }

  double? _averageDouble(Iterable<double?> values) {
    final validValues = values.whereType<double>().toList();
    if (validValues.isEmpty) return null;
    final total = validValues.reduce((sum, value) => sum + value);
    return total / validValues.length;
  }

  int? _averageInt(Iterable<int?> values) {
    final validValues = values.whereType<int>().toList();
    if (validValues.isEmpty) return null;
    final total = validValues.reduce((sum, value) => sum + value);
    return (total / validValues.length).round();
  }

  String _buildStressExplanation({
    required StressBand stressBand,
    required String? recommendation,
  }) {
    if (recommendation != null && recommendation.isNotEmpty) {
      return recommendation;
    }

    switch (stressBand) {
      case StressBand.high:
        return 'Your heart rate is elevated above baseline and recovery is reduced.';
      case StressBand.moderate:
        return 'Your body is showing some strain, but a short reset may help.';
      case StressBand.calm:
        return 'Signals are stable and close to your current baseline.';
    }
  }

  double _confidenceForBand(StressBand band) {
    switch (band) {
      case StressBand.high:
        return 0.92;
      case StressBand.moderate:
        return 0.81;
      case StressBand.calm:
        return 0.88;
    }
  }

  double _motionLevelFromActivity(int? activityScore) {
    if (activityScore == null) return 0;
    return (activityScore / 100).clamp(0, 1).toDouble();
  }

  List<int> _rollSeries(List<int> values, int nextValue) {
    final nextValues = List<int>.from(values);
    if (nextValues.isEmpty) {
      return [nextValue];
    }
    nextValues.removeAt(0);
    nextValues.add(nextValue);
    return nextValues;
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _breathingTimer?.cancel();
    super.dispose();
  }
}
