import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/widgets/glass_components.dart';
import '../providers/history_provider.dart';
import '../../../data/models/absen_model.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HistoryProvider>().fetchHistory();
    });
  }

  void _deleteAttendance(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Attendance'),
        content: const Text('Are you sure you want to delete this record?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final success = await context.read<HistoryProvider>().deleteAttendance(id);
      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Attendance deleted successfully'), backgroundColor: Colors.green),
          );
        } else {
          final errorMessage = context.read<HistoryProvider>().errorMessage;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(errorMessage ?? 'Failed to delete'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffoldBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Attendance History', style: TextStyle(color: Colors.white)),
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: Consumer<HistoryProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.history.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.errorMessage != null && provider.history.isEmpty) {
            return Center(child: Text('Error: ${provider.errorMessage}'));
          }

          if (provider.history.isEmpty) {
            return const Center(child: Text('No attendance history found.'));
          }

          return RefreshIndicator(
            onRefresh: () => provider.fetchHistory(),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: provider.history.length,
              separatorBuilder: (_, __) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final absen = provider.history[index];
                return _buildHistoryCard(absen);
              },
            ),
          );
        },
      ),
      ),
    );
  }

  Widget _buildHistoryCard(AbsenModel absen) {
    return GlassCard(
      padding: const EdgeInsets.all(16.0),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  absen.attendanceDate ?? '-',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _deleteAttendance(absen.id),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Check In', style: TextStyle(color: Colors.grey, fontSize: 12)),
                      Text(absen.checkInTime ?? '-', style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Check Out', style: TextStyle(color: Colors.grey, fontSize: 12)),
                      Text(absen.checkOutTime ?? '-', style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text('Location', style: TextStyle(color: Colors.grey, fontSize: 12)),
            Text(absen.checkInAddress ?? absen.checkInLocation ?? '${absen.checkInLat ?? '-'}, ${absen.checkInLng ?? '-'}', style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: Chip(
                label: Text(
                  (absen.status ?? 'Unknown').toUpperCase(),
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
                backgroundColor: absen.status == 'masuk' ? Colors.green : Colors.orange,
              ),
            ),
          ],
        ),
    );
  }
}
