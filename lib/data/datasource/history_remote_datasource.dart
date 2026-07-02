import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../network/api_client.dart';
import '../models/api_response.dart';
import '../models/absen_model.dart';

abstract class HistoryRemoteDataSource {
  Future<List<AbsenModel>> getHistory();
  Future<void> deleteAttendance(int id);
}

class HistoryRemoteDataSourceImpl implements HistoryRemoteDataSource {
  final ApiClient apiClient;

  HistoryRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<List<AbsenModel>> getHistory() async {
    try {
      final response = await apiClient.dio.get(ApiConstants.historyAbsen);
      final apiResponse = ApiResponse<List<AbsenModel>>.fromJson(
        response.data,
        (data) => (data as List).map((i) => AbsenModel.fromJson(i)).toList(),
      );
      if (apiResponse.data == null) {
        throw Exception(apiResponse.message);
      }
      return apiResponse.data!;
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? e.message);
    }
  }

  @override
  Future<void> deleteAttendance(int id) async {
    try {
      final response = await apiClient.dio.delete('${ApiConstants.deleteAbsen}?id=$id');
      final apiResponse = ApiResponse.fromJson(response.data, null);
      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception(apiResponse.message);
      }
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? e.message);
    }
  }
}
