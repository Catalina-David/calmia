import 'package:calmia_app/features/stress_monitoring/domain/models/stress_band.dart';

class StressAssessment {
  const StressAssessment({
    required this.score,
    required this.band,
    required this.confidence,
    required this.explanation,
  });
  final double score;
  final StressBand band;
  final double confidence;
  final String explanation;
}
// score = scor numeric 0..100

// band = calm / moderate / high

// confidence = cât de sigur este algoritmul

// explanation = explicație text