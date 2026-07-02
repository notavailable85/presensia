import '../../data/models/auth_data.dart';

abstract class AuthRepository {
  Future<AuthData> login(String email, String password);
  Future<AuthData> register(Map<String, dynamic> data);
  Future<void> logout();
}
