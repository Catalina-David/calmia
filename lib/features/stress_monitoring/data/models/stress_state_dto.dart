import 'package:calmia_app/features/stress_monitoring/domain/models/current_stress_state.dart';
import 'package:calmia_app/features/stress_monitoring/domain/models/stress_band.dart';

class StressStateDto {
  const StressStateDto({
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
  final String? stressBand;
  final String? recommendation;
  final DateTime? timestamp;

  factory StressStateDto.fromJson(Map<String, dynamic> json) {
    return StressStateDto(
      connected: json['connected'] == true,
      heartRate: _asInt(json['heartRate']),
      hrv: _asDouble(json['hrv']),
      activityScore: _asInt(json['activityScore']),
      temperatureDelta: _asDouble(json['temperatureDelta']),
      baselineHeartRate: _asDouble(json['baselineHeartRate']),
      baselineHrv: _asDouble(json['baselineHrv']),
      stressScore: _asDouble(json['stressScore']),
      stressBand: json['stressBand'] as String?,
      recommendation: json['recommendation'] as String?,
      timestamp: _asDateTime(json['timestamp']),
    );
  }

  CurrentStressState toDomain() {
    return CurrentStressState(
      connected: connected,
      heartRate: heartRate,
      hrv: hrv,
      activityScore: activityScore,
      temperatureDelta: temperatureDelta,
      baselineHeartRate: baselineHeartRate,
      baselineHrv: baselineHrv,
      stressScore: stressScore,
      stressBand: _toStressBand(stressBand),
      recommendation: recommendation,
      timestamp: timestamp,
    );
  }

  static int? _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.round();
    return null;
  }

  static double? _asDouble(Object? value) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    return null;
  }

  static DateTime? _asDateTime(Object? value) {
    if (value is! String || value.isEmpty) return null;
    return DateTime.tryParse(value)?.toLocal();
  }

  static StressBand _toStressBand(String? value) {
    switch (value?.toLowerCase()) {
      case 'high':
        return StressBand.high;
      case 'moderate':
        return StressBand.moderate;
      case 'calm':
      default:
        return StressBand.calm;
    }
  }
}
