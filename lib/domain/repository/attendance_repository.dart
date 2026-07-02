abstract class AttendanceRepository {
  Future<void> checkIn(double lat, double lng);
  Future<void> checkOut(double lat, double lng);
}
