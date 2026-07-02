import '../../domain/repository/auth_repository.dart';
import '../datasource/auth_remote_datasource.dart';
import '../models/auth_data.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;

  AuthRepositoryImpl({required this.remoteDataSource});

  @override
  Future<AuthData> login(String email, String password) {
    return remoteDataSource.login(email, password);
  }

  @override
  Future<AuthData> register(Map<String, dynamic> data) {
    return remoteDataSource.register(data);
  }

  @override
  Future<void> logout() async {
    return remoteDataSource.logout();
  }

  @override
  Future<List<dynamic>> getTrainings() async {
    return remoteDataSource.getTrainings();
  }
}
