import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/services/shared_prefs_service.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';
import 'data/network/api_client.dart';
import 'data/datasource/auth_remote_datasource.dart';
import 'data/repository/auth_repository_impl.dart';
import 'data/datasource/dashboard_remote_datasource.dart';
import 'data/repository/dashboard_repository_impl.dart';
import 'core/services/location_service.dart';
import 'data/datasource/attendance_remote_datasource.dart';
import 'data/repository/attendance_repository_impl.dart';
import 'data/datasource/profile_remote_datasource.dart';
import 'data/repository/profile_repository_impl.dart';
import 'data/datasource/history_remote_datasource.dart';
import 'data/repository/history_repository_impl.dart';
import 'presentation/auth/providers/auth_provider.dart';
import 'presentation/dashboard/providers/dashboard_provider.dart';
import 'presentation/attendance/providers/attendance_provider.dart';
import 'presentation/profile/providers/profile_provider.dart';
import 'presentation/history/providers/history_provider.dart';
import 'presentation/auth/screens/login_screen.dart';
import 'presentation/main_navigation.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SharedPrefsService.init();

  final apiClient = ApiClient();
  final authRemoteDataSource = AuthRemoteDataSourceImpl(apiClient: apiClient);
  final authRepository = AuthRepositoryImpl(remoteDataSource: authRemoteDataSource);
  
  final dashboardRemoteDataSource = DashboardRemoteDataSourceImpl(apiClient: apiClient);
  final dashboardRepository = DashboardRepositoryImpl(remoteDataSource: dashboardRemoteDataSource);
  
  final locationService = LocationService();
  final attendanceRemoteDataSource = AttendanceRemoteDataSourceImpl(apiClient: apiClient);
  final attendanceRepository = AttendanceRepositoryImpl(remoteDataSource: attendanceRemoteDataSource);
  
  final profileRemoteDataSource = ProfileRemoteDataSourceImpl(apiClient: apiClient);
  final profileRepository = ProfileRepositoryImpl(remoteDataSource: profileRemoteDataSource);

  final historyRemoteDataSource = HistoryRemoteDataSourceImpl(apiClient: apiClient);
  final historyRepository = HistoryRepositoryImpl(remoteDataSource: historyRemoteDataSource);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(repository: authRepository)),
        ChangeNotifierProvider(create: (_) => DashboardProvider(repository: dashboardRepository)),
        ChangeNotifierProvider(create: (_) => AttendanceProvider(repository: attendanceRepository, locationService: locationService)),
        ChangeNotifierProvider(create: (_) => ProfileProvider(repository: profileRepository)),
        ChangeNotifierProvider(create: (_) => HistoryProvider(repository: historyRepository)),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: const PresensiaApp(),
    ),
  );
}

class PresensiaApp extends StatelessWidget {
  const PresensiaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final token = SharedPrefsService.getToken();

    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          title: 'Presensia',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeProvider.themeMode,
          home: token != null ? const MainNavigation() : const LoginScreen(),
        );
      },
    );
  }
}
