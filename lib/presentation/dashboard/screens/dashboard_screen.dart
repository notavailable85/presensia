import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import '../../../core/widgets/glass_components.dart';
import '../../../core/services/location_service.dart';
import '../../../core/services/shared_prefs_service.dart';
import '../providers/dashboard_provider.dart';
import '../../attendance/providers/attendance_provider.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Position? _currentPosition;
  bool _isLoadingMap = true;
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashboardProvider>().fetchStats();
      _fetchLocationForMap();
    });
  }

  void _fetchLocationForMap() async {
    try {
      final position = await LocationService().getCurrentLocation();
      if (mounted) {
        setState(() {
          _currentPosition = position;
          _isLoadingMap = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingMap = false;
        });
      }
    }
  }

  void _handleAttendance(BuildContext context, bool isCheckIn) async {
    final provider = context.read<AttendanceProvider>();
    final success = isCheckIn ? await provider.checkIn() : await provider.checkOut();

    if (!context.mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.successMessage!), backgroundColor: Colors.green),
      );
      context.read<DashboardProvider>().fetchStats();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.errorMessage!), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = SharedPrefsService.getName() ?? 'User';
    final today = DateFormat('EEEE, d MMMM yyyy').format(DateTime.now());

    return GlassScaffoldBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => context.read<DashboardProvider>().fetchStats(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Good Morning', style: TextStyle(fontSize: 16, color: Colors.grey)),
                const SizedBox(height: 8),
                Text(name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(today, style: const TextStyle(fontSize: 14, color: Colors.grey)),
                const SizedBox(height: 32),
                const Text('Statistics', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                Consumer<DashboardProvider>(
                  builder: (context, provider, child) {
                    if (provider.isLoading && provider.stats == null) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (provider.errorMessage != null) {
                      return Center(child: Text('Error: ${provider.errorMessage}'));
                    }
                    
                    final stats = provider.stats;
                    return GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 1.5,
                      children: [
                        _StatCard(title: 'Total Hadir', value: stats?.totalMasuk.toString() ?? '0', color: Colors.green),
                        _StatCard(title: 'Total Terlambat', value: '0', color: Colors.orange), // Assuming from design
                        _StatCard(title: 'Total Tidak Hadir', value: '0', color: Colors.red), // Assuming from design
                        _StatCard(title: 'Status Hari Ini', value: stats?.sudahAbsenHariIni == true ? 'Hadir' : 'Belum', color: Colors.blue),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 32),
                Consumer<AttendanceProvider>(
                  builder: (context, attendance, child) {
                    return Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: attendance.isLoading ? null : () => _handleAttendance(context, true),
                            icon: attendance.isLoading 
                              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                              : const Icon(Icons.login),
                            label: const Text('Check In'),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              backgroundColor: Colors.green,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: attendance.isLoading ? null : () => _handleAttendance(context, false),
                            icon: attendance.isLoading 
                              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                              : const Icon(Icons.logout),
                            label: const Text('Check Out'),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              backgroundColor: Colors.orange,
                            ),
                          ),
                        ),
                      ],
                    );
                  }
                ),
                const SizedBox(height: 32),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    height: 200,
                    width: double.infinity,
                    color: Colors.grey[200],
                    child: _isLoadingMap
                        ? const Center(child: CircularProgressIndicator())
                        : _currentPosition == null
                            ? const Center(child: Text('Failed to load location.'))
                            : GoogleMap(
                                initialCameraPosition: CameraPosition(
                                  target: LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
                                  zoom: 15,
                                ),
                                myLocationEnabled: true,
                                myLocationButtonEnabled: false,
                                zoomControlsEnabled: false,
                                markers: {
                                  Marker(
                                    markerId: const MarkerId('currentLocation'),
                                    position: LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
                                  ),
                                },
                              ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;

  const _StatCard({required this.title, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(title, style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(fontSize: 24, color: color, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
