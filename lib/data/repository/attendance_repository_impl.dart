import '../../domain/repository/attendance_repository.dart';
import '../datasource/attendance_remote_datasource.dart';

class AttendanceRepositoryImpl implements AttendanceRepository {
  final AttendanceRemoteDataSource remoteDataSource;

  AttendanceRepositoryImpl({required this.remoteDataSource});

  @override
  Future<void> checkIn(double lat, double lng) {
    return remoteDataSource.checkIn(lat, lng);
  }

  @override
  Future<void> checkOut(double lat, double lng) {
    return remoteDataSource.checkOut(lat, lng);
  }
}
