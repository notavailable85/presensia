import '../../data/models/absen_model.dart';

abstract class HistoryRepository {
  Future<List<AbsenModel>> getHistory();
  Future<void> deleteAttendance(int id);
}
