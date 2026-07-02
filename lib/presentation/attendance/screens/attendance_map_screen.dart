import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/services/location_service.dart';
import '../../../core/services/shared_prefs_service.dart';
import '../providers/attendance_provider.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../../history/providers/history_provider.dart';
import '../../profile/providers/profile_provider.dart';

class AttendanceMapScreen extends StatefulWidget {
  final bool isCheckIn;

  const AttendanceMapScreen({super.key, required this.isCheckIn});

  @override
  State<AttendanceMapScreen> createState() => _AttendanceMapScreenState();
}

class _AttendanceMapScreenState extends State<AttendanceMapScreen> {
  Position? _currentPosition;
  Placemark? _placemark;
  bool _isLoadingMap = true;
  late Timer _timer;
  DateTime _now = DateTime.now();
  
  final LatLng _officeLocation = const LatLng(-6.21068, 106.81333);

  // Colors
  final Color _primaryColor = const Color(0xFF1E88E5);
  final Color _successColor = const Color(0xFF34C759);
  final Color _dangerColor = const Color(0xFFEF4444);
  final Color _bgColor = const Color(0xFFFFFFFF);
  final Color _textPrimary = const Color(0xFF1C1C1E);
  final Color _textSecondary = const Color(0xFF6B7280);

  @override
  void initState() {
    super.initState();
    _fetchLocationAndAddress();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _now = DateTime.now();
        });
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  Future<void> _fetchLocationAndAddress() async {
    try {
      final position = await LocationService().getCurrentLocation();
      if (!mounted) return;

      setState(() {
        _currentPosition = position;
      });

      try {
        List<Placemark> placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );
        if (mounted && placemarks.isNotEmpty) {
          setState(() {
            _placemark = placemarks.first;
          });
        }
      } catch (e) {
        // Ignore geocoding errors for emulator compatibility
      }

      if (mounted) {
        setState(() {
          _isLoadingMap = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingMap = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mendapatkan lokasi: $e')),
        );
      }
    }
  }

  void _submitAttendance() async {
    final provider = context.read<AttendanceProvider>();
    final success = widget.isCheckIn ? await provider.checkIn() : await provider.checkOut();

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.successMessage!), backgroundColor: _successColor),
      );
      context.read<DashboardProvider>().fetchStats();
      context.read<HistoryProvider>().fetchHistory();
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.errorMessage!), backgroundColor: _dangerColor),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: Stack(
        children: [
          // Background Google Maps
          _buildGoogleMap(),

          // Back Button
          Positioned(
            top: MediaQuery.of(context).padding.top + 16,
            left: 16,
            child: CircleAvatar(
              backgroundColor: Colors.white,
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.black),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),

          // Draggable Bottom Sheet
          DraggableScrollableSheet(
            initialChildSize: 0.42,
            minChildSize: 0.42,
            maxChildSize: 0.42,
            builder: (context, scrollController) {
              return _buildBottomSheet(scrollController);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildGoogleMap() {
    if (_isLoadingMap) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_currentPosition == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Gagal memuat peta', style: GoogleFonts.poppins(color: _textPrimary)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                setState(() => _isLoadingMap = true);
                _fetchLocationAndAddress();
              },
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    return GoogleMap(
      initialCameraPosition: CameraPosition(
        target: LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
        zoom: 16,
      ),
      myLocationEnabled: true,
      myLocationButtonEnabled: true,
      zoomControlsEnabled: true,
      markers: {
        Marker(
          markerId: const MarkerId('office'),
          position: _officeLocation,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          infoWindow: const InfoWindow(title: 'PPKD Jakarta Pusat'),
        ),
      },
      circles: {
        Circle(
          circleId: const CircleId('radius'),
          center: _officeLocation,
          radius: 500,
          fillColor: _primaryColor.withValues(alpha: 0.15),
          strokeColor: _primaryColor,
          strokeWidth: 1,
        ),
      },
    );
  }

  Widget _buildBottomSheet(ScrollController scrollController) {
    final profileProv = context.watch<ProfileProvider>();
    final name = SharedPrefsService.getName() ?? profileProv.profile?.name ?? 'Pengguna';
    
    // Safe fallback for date format without intl initialization:
    final dayNames = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    final monthNames = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    final formattedDate = '${dayNames[_now.weekday - 1]}, ${_now.day} ${monthNames[_now.month - 1]}';

    final timeStr = DateFormat('HH:mm').format(_now);
    
    String fullAddress = 'Mencari lokasi...';
    if (_placemark != null) {
      fullAddress = [
        _placemark!.street,
        _placemark!.subLocality,
        _placemark!.locality,
        _placemark!.subAdministrativeArea,
        _placemark!.postalCode,
      ].where((e) => e != null && e.isNotEmpty).join(', ');
      if (fullAddress.isEmpty) fullAddress = 'Lokasi tidak diketahui';
    }

    final historyProv = context.watch<HistoryProvider>();
    final todayAbsen = historyProv.history.isNotEmpty ? historyProv.history.first : null;
    final checkInTimeDisplay = todayAbsen?.checkInTime ?? '--:--';

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -2)),
        ],
      ),
      child: SingleChildScrollView(
        controller: scrollController,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle Indicator
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),

            // Header (Name, Date, Badge)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Presensi Hari Ini, $name',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: _textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        formattedDate,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: _textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _successColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'HADIR',
                    style: GoogleFonts.poppins(
                      color: _successColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Time & Check-in Info
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      timeStr,
                      style: GoogleFonts.poppins(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: _textPrimary,
                        height: 1,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'WIB',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: _textPrimary,
                      ),
                    ),
                  ],
                ),
                if (!widget.isCheckIn)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Check In:',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: _textSecondary,
                        ),
                      ),
                      Text(
                        checkInTimeDisplay,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: _textPrimary,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 12),

            // Address & Coordinates Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.location_on, color: _dangerColor, size: 16),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          fullAddress,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: _textPrimary,
                            height: 1.3,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  if (_currentPosition != null) ...[
                    const SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.only(left: 22),
                      child: Text(
                        'Lat ${_currentPosition!.latitude.toStringAsFixed(5)}, Lng ${_currentPosition!.longitude.toStringAsFixed(5)}',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: _textSecondary,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),

            // Radius Info
            Row(
              children: [
                Icon(Icons.info_outline, color: _primaryColor, size: 14),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Radius 500m dari kantor. Pastikan GPS stabil.',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: _textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Button Check In/Out
            Consumer<AttendanceProvider>(
              builder: (context, provider, child) {
                return SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton.icon(
                    onPressed: provider.isLoading ? null : _submitAttendance,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: widget.isCheckIn ? _successColor : _dangerColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                      shadowColor: (widget.isCheckIn ? _successColor : _dangerColor).withValues(alpha: 0.4),
                    ),
                    icon: provider.isLoading 
                        ? const SizedBox(
                            width: 18, 
                            height: 18, 
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                          )
                        : Icon(widget.isCheckIn ? Icons.login : Icons.logout, size: 20),
                    label: Text(
                      widget.isCheckIn ? 'CHECK IN' : 'CHECK OUT',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                );
              }
            ),
          ],
        ),
      ),
    );
  }
}
