import 'dart:async';
import 'dart:math' as math;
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
import '../../history/providers/history_provider.dart';
import '../../attendance/screens/attendance_map_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Position? _currentPosition;
  bool _isLoadingMap = true;
  Timer? _timer;
  DateTime _now = DateTime.now();
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashboardProvider>().fetchStats();
      context.read<HistoryProvider>().fetchHistory();
      _fetchLocationForMap();
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer t) {
      if (mounted) {
        setState(() {
          _now = DateTime.now();
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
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



  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour >= 0 && hour < 11) {
      return 'Selamat Pagi';
    } else if (hour >= 11 && hour < 15) {
      return 'Selamat Siang';
    } else if (hour >= 15 && hour < 18) {
      return 'Selamat Sore';
    } else {
      return 'Selamat Malam';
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_getGreeting(), style: const TextStyle(fontSize: 16, color: Colors.grey)),
                          const SizedBox(height: 4),
                          Text(name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text(today, style: const TextStyle(fontSize: 14, color: Colors.grey)),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: MediaQuery.of(context).size.width * 0.3,
                      height: MediaQuery.of(context).size.width * 0.3,
                      child: CustomPaint(
                        painter: AnalogClockPainter(_now),
                      ),
                    ),
                  ],
                ),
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
                        _StatCard(title: 'Total Absen', value: stats?.totalAbsen.toString() ?? '0', color: Colors.blue),
                        _StatCard(title: 'Total Masuk', value: stats?.totalMasuk.toString() ?? '0', color: Colors.green),
                        _StatCard(title: 'Total Izin', value: stats?.totalIzin.toString() ?? '0', color: Colors.orange),
                        _StatCard(title: 'Status Hari Ini', value: stats?.sudahAbsenHariIni == true ? 'Hadir' : 'Belum', color: Colors.purple),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 32),
                Consumer<AttendanceProvider>(
                  builder: (context, attendance, child) {
                    final historyProv = context.watch<HistoryProvider>();
                    
                    // Karena backend mungkin menggunakan tanggal mock, kita ambil data pertama 
                    // sebagai data absensi terakhir jika history tidak kosong.
                    // Untuk lebih aman, cek juga dari stats apakah hari ini sudah absen.
                    final stats = context.watch<DashboardProvider>().stats;
                    final isCheckedInStats = stats?.sudahAbsenHariIni ?? false;
                    
                    final todayAbsen = historyProv.history.isNotEmpty ? historyProv.history.first : null;
                    
                    // Kita asumsikan jika isCheckedInStats true, maka data pertama adalah absen hari ini
                    final hasCheckedIn = isCheckedInStats || (todayAbsen?.checkInTime != null);
                    final hasCheckedOut = isCheckedInStats && (todayAbsen?.checkOutTime != null);
                    
                    final checkInStr = (hasCheckedIn && todayAbsen != null) ? (todayAbsen.checkInTime ?? '--:--') : '--:--';
                    final checkOutStr = (hasCheckedOut && todayAbsen != null) ? (todayAbsen.checkOutTime ?? '--:--') : '--:--';

                    return GlassCard(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          const Icon(Icons.access_time, size: 40, color: Colors.blueAccent),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Masuk: $checkInStr', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                const SizedBox(height: 4),
                                Text('Pulang: $checkOutStr', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                              ],
                            ),
                          ),
                          ElevatedButton(
                            onPressed: hasCheckedOut
                              ? null
                              : () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => AttendanceMapScreen(isCheckIn: !hasCheckedIn),
                                    ),
                                  );
                                },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: hasCheckedIn ? Colors.orange : Colors.green,
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            ),
                            child: Text(hasCheckedIn ? 'Check Out' : 'Check In', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                          ),
                        ],
                      ),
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

class AnalogClockPainter extends CustomPainter {
  final DateTime datetime;

  AnalogClockPainter(this.datetime);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width / 2, size.height / 2);

    final paintCircle = Paint()
      ..color = Colors.white.withValues(alpha: 0.8)
      ..style = PaintingStyle.fill;
    
    final paintBorder = Paint()
      ..color = Colors.blueAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;

    canvas.drawCircle(center, radius, paintCircle);
    canvas.drawCircle(center, radius, paintBorder);

    // Dial marks
    final markPaint = Paint()
      ..color = Colors.blueAccent.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (int i = 0; i < 12; i++) {
      final angle = i * 30 * math.pi / 180;
      final start = Offset(
        center.dx + (radius * 0.85) * math.sin(angle),
        center.dy - (radius * 0.85) * math.cos(angle),
      );
      final end = Offset(
        center.dx + radius * math.sin(angle),
        center.dy - radius * math.cos(angle),
      );
      canvas.drawLine(start, end, markPaint);
    }

    // Hands
    final secHandPaint = Paint()
      ..color = Colors.red
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
      
    final minHandPaint = Paint()
      ..color = Colors.black87
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final hourHandPaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    final sec = datetime.second;
    final min = datetime.minute;
    final hour = datetime.hour;

    // Calculations
    final secAngle = (sec * 6) * math.pi / 180;
    final minAngle = ((min * 6) + (sec * 0.1)) * math.pi / 180;
    final hourAngle = ((hour % 12 * 30) + (min * 0.5)) * math.pi / 180;

    // Draw Hour
    final hourRadius = radius * 0.5;
    final hourX = center.dx + hourRadius * math.sin(hourAngle);
    final hourY = center.dy - hourRadius * math.cos(hourAngle);
    canvas.drawLine(center, Offset(hourX, hourY), hourHandPaint);

    // Draw Minute
    final minRadius = radius * 0.7;
    final minX = center.dx + minRadius * math.sin(minAngle);
    final minY = center.dy - minRadius * math.cos(minAngle);
    canvas.drawLine(center, Offset(minX, minY), minHandPaint);

    // Draw Second
    final secRadius = radius * 0.9;
    final secX = center.dx + secRadius * math.sin(secAngle);
    final secY = center.dy - secRadius * math.cos(secAngle);
    canvas.drawLine(center, Offset(secX, secY), secHandPaint);

    // Center dot
    canvas.drawCircle(center, 4, Paint()..color = Colors.blueAccent);
  }

  @override
  bool shouldRepaint(AnalogClockPainter oldDelegate) {
    return oldDelegate.datetime != datetime;
  }
}
