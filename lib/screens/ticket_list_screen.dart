import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../logic/sla_rules.dart';
import '../models/ticket_model.dart';
import '../services/ticket_provider.dart';
import '../widgets/state_views.dart';
import '../widgets/ticket_badges.dart';

class TicketListScreen extends StatefulWidget {
  const TicketListScreen({super.key});

  @override
  State<TicketListScreen> createState() => _TicketListScreenState();
}

class _TicketListScreenState extends State<TicketListScreen> {
  TicketStatus? _selectedStatus;
  final DateFormat _dateFormat = DateFormat('dd MMM yyyy, HH:mm');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TicketProvider>().loadTickets();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TicketProvider>();
    final allTickets = provider.tickets;
    final filteredTickets = _selectedStatus == null
        ? allTickets
        : allTickets.where((t) => t.status == _selectedStatus).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('IT Helpdesk SLA'),
        actions: [
          IconButton(
            tooltip: 'Laporan SLA',
            icon: const Icon(Icons.analytics_outlined),
            onPressed: () => context.push('/report'),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterBar(allTickets.length, provider.activeOverdueCount),
          Expanded(
            child: _buildBody(provider, filteredTickets),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/ticket/new'),
        icon: const Icon(Icons.add),
        label: const Text('Buat Tiket'),
      ),
    );
  }

  Widget _buildFilterBar(int totalCount, int overdueCount) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade300),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Total: $totalCount tiket',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(width: 12),
              if (overdueCount > 0)
                Text(
                  '• $overdueCount Terlambat',
                  style: TextStyle(
                    color: Colors.red.shade700,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Semua'),
                  selected: _selectedStatus == null,
                  onSelected: (_) => setState(() => _selectedStatus = null),
                ),
                const SizedBox(width: 8),
                ...TicketStatus.values.map(
                  (status) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(status.label),
                      selected: _selectedStatus == status,
                      onSelected: (_) =>
                          setState(() => _selectedStatus = status),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(TicketProvider provider, List<TicketModel> tickets) {
    if (provider.isLoading) {
      return const LoadingStateView();
    }

    if (provider.errorMessage != null) {
      return ErrorStateView(
        message: provider.errorMessage!,
        onRetry: provider.loadTickets,
      );
    }

    if (tickets.isEmpty) {
      return EmptyStateView(
        title: _selectedStatus == null
            ? 'Belum ada tiket keluhan'
            : 'Tidak ada tiket berstatus ${_selectedStatus!.label}',
        subtitle: _selectedStatus == null
            ? 'Tekan tombol "Buat Tiket" untuk mencatat keluhan IT baru.'
            : 'Pilih filter lain atau buat tiket baru.',
      );
    }

    return RefreshIndicator(
      onRefresh: provider.loadTickets,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
        itemCount: tickets.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final ticket = tickets[index];
          final overdue = ticket.isOverdue();

          return Card(
            elevation: overdue ? 2 : 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: overdue
                  ? BorderSide(color: Colors.red.shade400, width: 1.5)
                  : BorderSide(color: Colors.grey.shade300),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => context.push('/ticket/${ticket.id}'),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        PriorityBadge(priority: ticket.priority),
                        const SizedBox(width: 6),
                        StatusBadge(status: ticket.status),
                        const Spacer(),
                        if (overdue) const OverdueBadge(),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      ticket.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${ticket.category} • Pelapor: ${ticket.reporter}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey.shade700,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.schedule,
                          size: 16,
                          color: overdue ? Colors.red.shade700 : Colors.grey,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            'Batas SLA: ${_dateFormat.format(ticket.slaDeadline)}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight:
                                  overdue ? FontWeight.bold : FontWeight.normal,
                              color: overdue
                                  ? Colors.red.shade700
                                  : Colors.grey.shade800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (ticket.technician != null &&
                        ticket.technician!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.engineering_outlined,
                            size: 16,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Teknisi: ${ticket.technician}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
