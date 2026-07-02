import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../models/api_response.dart';
import '../models/auth_data.dart';
import '../network/api_client.dart';

abstract class AuthRemoteDataSource {
  Future<AuthData> login(String email, String password);
  Future<AuthData> register(Map<String, dynamic> data);
  Future<List<dynamic>> getTrainings();
  Future<void> logout();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiClient apiClient;

  AuthRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<AuthData> login(String email, String password) async {
    try {
      final response = await apiClient.dio.post(
        ApiConstants.login,
        data: {'email': email, 'password': password},
      );
      final apiResponse = ApiResponse<AuthData>.fromJson(
        response.data,
        (data) => AuthData.fromJson(data as Map<String, dynamic>),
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
  Future<AuthData> register(Map<String, dynamic> data) async {
    try {
      final response = await apiClient.dio.post(
        ApiConstants.register,
        data: data,
      );
      final apiResponse = ApiResponse<AuthData>.fromJson(
        response.data,
        (data) => AuthData.fromJson(data as Map<String, dynamic>),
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
  Future<void> logout() async {
    try {
      await apiClient.dio.post(ApiConstants.logout);
    } catch (e) {
      // Ignore logout errors
    }
  }

  @override
  Future<List<dynamic>> getTrainings() async {
    try {
      final response = await apiClient.dio.get('/trainings');
      return response.data['data'] as List<dynamic>;
    } catch (e) {
      return [];
    }
  }
}
