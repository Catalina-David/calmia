import 'package:calmia_app/features/stress_monitoring/domain/models/current_stress_state.dart';

abstract class StressRepository {
  Future<CurrentStressState> getCurrentStress();
}
