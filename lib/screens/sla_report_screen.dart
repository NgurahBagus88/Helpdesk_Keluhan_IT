import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/ticket_provider.dart';
import '../widgets/state_views.dart';

class SlaReportScreen extends StatelessWidget {
  const SlaReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TicketProvider>();
    final total = provider.totalTickets;
    final completed = provider.totalCompletedCount;
    final onTime = provider.onTimeCompletedCount;
    final lateCompleted = provider.lateCompletedCount;
    final activeOverdue = provider.activeOverdueCount;
    final percentage = provider.onTimePercentage;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan SLA'),
      ),
      body: provider.isLoading
          ? const LoadingStateView()
          : total == 0
              ? const EmptyStateView(
                  title: 'Belum ada data untuk laporan',
                  subtitle:
                      'Buat dan selesaikan tiket terlebih dahulu untuk melihat performa SLA.',
                  icon: Icons.bar_chart_outlined,
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Card(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            Text(
                              'Persentase Selesai Tepat Waktu',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${percentage.toStringAsFixed(1)}%',
                              style: Theme.of(context)
                                  .textTheme
                                  .displayMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onPrimaryContainer,
                                  ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              completed == 0
                                  ? 'Belum ada tiket berstatus Selesai'
                                  : '$onTime dari $completed tiket selesai tepat waktu',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _statTile(
                      context,
                      icon: Icons.confirmation_number_outlined,
                      label: 'Total Semua Tiket',
                      value: '$total',
                      color: Colors.blue,
                    ),
                    _statTile(
                      context,
                      icon: Icons.check_circle_outline,
                      label: 'Total Tiket Selesai',
                      value: '$completed',
                      color: Colors.teal,
                    ),
                    _statTile(
                      context,
                      icon: Icons.verified_outlined,
                      label: 'Selesai Tepat Waktu (<= SLA)',
                      value: '$onTime',
                      color: Colors.green,
                    ),
                    _statTile(
                      context,
                      icon: Icons.history_toggle_off,
                      label: 'Selesai Melewati SLA',
                      value: '$lateCompleted',
                      color: Colors.orange,
                    ),
                    _statTile(
                      context,
                      icon: Icons.warning_amber_rounded,
                      label: 'Tiket Aktif Terlambat',
                      value: '$activeOverdue',
                      color: Colors.red,
                    ),
                  ],
                ),
    );
  }

  Widget _statTile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.15),
          child: Icon(icon, color: color),
        ),
        title: Text(label),
        trailing: Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ),
    );
  }
}
