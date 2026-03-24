import 'package:calmia_app/core/network/api_client.dart';
import 'package:calmia_app/features/stress_monitoring/data/datasources/calmia_remote_data_source.dart';
import 'package:calmia_app/features/stress_monitoring/data/repositories/stress_repository_impl.dart';
import 'package:calmia_app/features/stress_monitoring/domain/repositories/stress_repository.dart';
import 'package:calmia_app/features/stress_monitoring/presentation/providers/calmia_controller.dart';
import 'package:calmia_app/features/stress_monitoring/presentation/providers/calmia_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

final calmiaRemoteDataSourceProvider = Provider<CalmiaRemoteDataSource>((ref) {
  return CalmiaRemoteDataSource(ref.watch(apiClientProvider));
});

final stressRepositoryProvider = Provider<StressRepository>((ref) {
  return StressRepositoryImpl(ref.watch(calmiaRemoteDataSourceProvider));
});

final calmiaProvider = StateNotifierProvider<CalmiaController, CalmiaState>((
  ref,
) {
  return CalmiaController(
    stressRepository: ref.watch(stressRepositoryProvider),
    apiClient: ref.watch(apiClientProvider),
  );
});
