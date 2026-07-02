import 'package:flutter/material.dart';
import '../../../core/services/shared_prefs_service.dart';
import '../../../domain/repository/auth_repository.dart';
import '../../../data/models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository repository;
  
  AuthProvider({required this.repository});

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;

  List<dynamic> _trainings = [];
  List<dynamic> get trainings => _trainings;

  Future<void> fetchTrainings() async {
    try {
      _trainings = await repository.getTrainings();
      notifyListeners();
    } catch (e) {
      // ignore errors
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final authData = await repository.login(email, password);
      await _saveSession(authData.token, authData.user);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String jenisKelamin,
    required int batchId,
    required int trainingId,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = {
        'name': name,
        'email': email,
        'jenis_kelamin': jenisKelamin,
        'batch_id': batchId,
        'training_id': trainingId,
        'password': password,
      };
      final authData = await repository.register(data);
      await _saveSession(authData.token, authData.user);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await repository.logout();
    await SharedPrefsService.clearUserData();
    await SharedPrefsService.removeToken();
    _currentUser = null;
    notifyListeners();
  }

  Future<void> _saveSession(String token, UserModel user) async {
    await SharedPrefsService.saveToken(token);
    await SharedPrefsService.saveUserData(
      userId: user.id,
      name: user.name,
      email: user.email,
    );
    _currentUser = user;
  }
}
