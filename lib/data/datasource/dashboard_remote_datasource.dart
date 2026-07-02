import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../models/api_response.dart';
import '../models/stats_model.dart';
import '../network/api_client.dart';

abstract class DashboardRemoteDataSource {
  Future<StatsModel> getStats();
}

class DashboardRemoteDataSourceImpl implements DashboardRemoteDataSource {
  final ApiClient apiClient;

  DashboardRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<StatsModel> getStats() async {
    try {
      final response = await apiClient.dio.get(ApiConstants.absenStats);
      final apiResponse = ApiResponse<StatsModel>.fromJson(
        response.data,
        (data) => StatsModel.fromJson(data as Map<String, dynamic>),
      );
      if (apiResponse.data == null) {
        throw Exception(apiResponse.message);
      }
      return apiResponse.data!;
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? e.message);
    }
  }
}
