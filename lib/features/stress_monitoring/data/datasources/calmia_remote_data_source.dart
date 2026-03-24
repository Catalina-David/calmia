import 'package:calmia_app/core/network/api_client.dart';
import 'package:calmia_app/features/stress_monitoring/data/models/stress_state_dto.dart';

class CalmiaRemoteDataSource {
  const CalmiaRemoteDataSource(this._apiClient);

  final ApiClient _apiClient;

  Future<StressStateDto> fetchCurrentStress() async {
    final json = await _apiClient.getJson('/api/calmia/stress/current');
    return StressStateDto.fromJson(json);
  }
}
