import '../../domain/repository/history_repository.dart';
import '../datasource/history_remote_datasource.dart';
import '../models/absen_model.dart';

class HistoryRepositoryImpl implements HistoryRepository {
  final HistoryRemoteDataSource remoteDataSource;

  HistoryRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<AbsenModel>> getHistory() {
    return remoteDataSource.getHistory();
  }

  @override
  Future<void> deleteAttendance(int id) {
    return remoteDataSource.deleteAttendance(id);
  }
}
