import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import '../../core/constants/api_constants.dart';
import '../network/api_client.dart';
import '../models/api_response.dart';

abstract class AttendanceRemoteDataSource {
  Future<void> checkIn(double lat, double lng);
  Future<void> checkOut(double lat, double lng);
}

class AttendanceRemoteDataSourceImpl implements AttendanceRemoteDataSource {
  final ApiClient apiClient;

  AttendanceRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<void> checkIn(double lat, double lng) async {
    try {
      final now = DateTime.now();
      final date = DateFormat('yyyy-MM-dd').format(now);
      final time = DateFormat('HH:mm').format(now);

      final response = await apiClient.dio.post(
        ApiConstants.absenCheckIn,
        data: {
          "attendance_date": date,
          "check_in": time,
          "check_in_lat": lat.toString(),
          "check_in_lng": lng.toString(),
          "check_in_address": "Location Address", 
          "status": "masuk"
        },
      );
      final apiResponse = ApiResponse.fromJson(response.data, null);
      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception(apiResponse.message);
      }
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? e.message);
    }
  }

  @override
  Future<void> checkOut(double lat, double lng) async {
    try {
      final now = DateTime.now();
      final date = DateFormat('yyyy-MM-dd').format(now);
      final time = DateFormat('HH:mm').format(now);

      final response = await apiClient.dio.post(
        ApiConstants.absenCheckOut,
        data: {
          "attendance_date": date,
          "check_out": time,
          "check_out_lat": lat.toString(),
          "check_out_lng": lng.toString(),
          "check_out_location": "$lat, $lng",
          "check_out_address": "Location Address"
        },
      );
      final apiResponse = ApiResponse.fromJson(response.data, null);
      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception(apiResponse.message);
      }
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? e.message);
    }
  }
}
