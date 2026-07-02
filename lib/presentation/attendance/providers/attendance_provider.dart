import 'package:flutter/material.dart';
import '../../../domain/repository/attendance_repository.dart';
import '../../../core/services/location_service.dart';

class AttendanceProvider extends ChangeNotifier {
  final AttendanceRepository repository;
  final LocationService locationService;

  AttendanceProvider({
    required this.repository,
    required this.locationService,
  });

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  String? _successMessage;
  String? get successMessage => _successMessage;

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
  }

  Future<bool> checkIn() async {
    _isLoading = true;
    clearMessages();
    notifyListeners();

    try {
      final position = await locationService.getCurrentLocation();
      await repository.checkIn(position.latitude, position.longitude);
      _successMessage = 'Berhasil melakukan Check In!';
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

  Future<bool> checkOut() async {
    _isLoading = true;
    clearMessages();
    notifyListeners();

    try {
      final position = await locationService.getCurrentLocation();
      await repository.checkOut(position.latitude, position.longitude);
      _successMessage = 'Berhasil melakukan Check Out!';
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
