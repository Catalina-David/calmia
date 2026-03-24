import 'package:calmia_app/features/stress_monitoring/data/datasources/calmia_remote_data_source.dart';
import 'package:calmia_app/features/stress_monitoring/domain/models/current_stress_state.dart';
import 'package:calmia_app/features/stress_monitoring/domain/repositories/stress_repository.dart';

class StressRepositoryImpl implements StressRepository {
  const StressRepositoryImpl(this._remoteDataSource);

  final CalmiaRemoteDataSource _remoteDataSource;

  @override
  Future<CurrentStressState> getCurrentStress() async {
    final dto = await _remoteDataSource.fetchCurrentStress();
    return dto.toDomain();
  }
}
