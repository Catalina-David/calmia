import 'package:calmia_app/features/stress_monitoring/domain/models/stress_band.dart';

class CurrentStressState {
  const CurrentStressState({
    required this.connected,
    required this.heartRate,
    required this.hrv,
    required this.activityScore,
    required this.temperatureDelta,
    required this.baselineHeartRate,
    required this.baselineHrv,
    required this.stressScore,
    required this.stressBand,
    required this.recommendation,
    required this.timestamp,
  });

  final bool connected;
  final int? heartRate;
  final double? hrv;
  final int? activityScore;
  final double? temperatureDelta;
  final double? baselineHeartRate;
  final double? baselineHrv;
  final double? stressScore;
  final StressBand stressBand;
  final String? recommendation;
  final DateTime? timestamp;
}
