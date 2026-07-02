import '../../domain/repository/dashboard_repository.dart';
import '../datasource/dashboard_remote_datasource.dart';
import '../models/stats_model.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  final DashboardRemoteDataSource remoteDataSource;

  DashboardRepositoryImpl({required this.remoteDataSource});

  @override
  Future<StatsModel> getStats() {
    return remoteDataSource.getStats();
  }
}
