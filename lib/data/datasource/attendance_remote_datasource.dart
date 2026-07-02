import 'package:dio/dio.dart';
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
      final response = await apiClient.dio.post(
        ApiConstants.absenCheckIn,
        data: {
          'lat': lat,
          'lng': lng,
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
      final response = await apiClient.dio.post(
        ApiConstants.absenCheckOut,
        data: {
          'lat': lat,
          'lng': lng,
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
