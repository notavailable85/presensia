import 'package:flutter/material.dart';
import '../../../domain/repository/history_repository.dart';
import '../../../data/models/absen_model.dart';

class HistoryProvider extends ChangeNotifier {
  final HistoryRepository repository;

  HistoryProvider({required this.repository});

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  List<AbsenModel> _history = [];
  List<AbsenModel> get history => _history;

  Future<void> fetchHistory() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _history = await repository.getHistory();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteAttendance(int id) async {
    try {
      await repository.deleteAttendance(id);
      _history.removeWhere((item) => item.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }
}
