import 'package:flutter/material.dart';
import '../../../core/services/shared_prefs_service.dart';
import '../../../domain/repository/profile_repository.dart';
import '../../../data/models/user_model.dart';

class ProfileProvider extends ChangeNotifier {
  final ProfileRepository repository;

  ProfileProvider({required this.repository});

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  UserModel? _profile;
  UserModel? get profile => _profile;

  Future<void> fetchProfile() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _profile = await repository.getProfile();
      // Update local storage just in case
      await SharedPrefsService.saveUserData(
        userId: _profile!.id,
        name: _profile!.name,
        email: _profile!.email,
      );
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateProfile(String name, String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _profile = await repository.updateProfile({'name': name, 'email': email});
      await SharedPrefsService.saveUserData(
        userId: _profile!.id,
        name: _profile!.name,
        email: _profile!.email,
      );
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
}
