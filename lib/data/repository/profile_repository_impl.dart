import '../../domain/repository/profile_repository.dart';
import '../datasource/profile_remote_datasource.dart';
import '../models/user_model.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteDataSource remoteDataSource;

  ProfileRepositoryImpl({required this.remoteDataSource});

  @override
  Future<UserModel> getProfile() {
    return remoteDataSource.getProfile();
  }

  @override
  Future<UserModel> updateProfile(Map<String, dynamic> data) {
    return remoteDataSource.updateProfile(data);
  }
}
