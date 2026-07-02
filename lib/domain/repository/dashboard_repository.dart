import '../../data/models/stats_model.dart';

abstract class DashboardRepository {
  Future<StatsModel> getStats();
}
