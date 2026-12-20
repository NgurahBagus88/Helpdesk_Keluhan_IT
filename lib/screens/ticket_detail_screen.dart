import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../logic/sla_rules.dart';
import '../models/ticket_model.dart';
import '../services/ticket_provider.dart';
import '../widgets/state_views.dart';
import '../widgets/ticket_badges.dart';

class TicketDetailScreen extends StatefulWidget {
  const TicketDetailScreen({super.key, required this.ticketId});

  final int ticketId;

  @override
  State<TicketDetailScreen> createState() => _TicketDetailScreenState();
}

class _TicketDetailScreenState extends State<TicketDetailScreen> {
  final _techFormKey = GlobalKey<FormState>();
  final _techController = TextEditingController();
  final DateFormat _dateFormat = DateFormat('dd MMM yyyy, HH:mm');

  @override
  void dispose() {
    _techController.dispose();
    super.dispose();
  }

  Future<void> _assignTechnician(TicketModel ticket) async {
    if (!_techFormKey.currentState!.validate()) return;
    final success = await context
        .read<TicketProvider>()
        .assignTechnician(ticket.id!, _techController.text);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Teknisi berhasil diperbarui'
              : 'Gagal memperbarui teknisi',
        ),
      ),
    );
  }

  Future<void> _changeStatus(TicketModel ticket, TicketStatus newStatus) async {
    final success = await context
        .read<TicketProvider>()
        .updateStatus(ticket.id!, newStatus);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Status diubah menjadi ${newStatus.label}'
              : 'Gagal mengubah status',
        ),
      ),
    );
  }

  Future<void> _confirmDelete(TicketModel ticket) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Tiket?'),
        content: Text(
          'Tiket "${ticket.title}" akan dihapus secara permanen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    final success =
        await context.read<TicketProvider>().deleteTicket(ticket.id!);
    if (!mounted) return;
    if (success) {
      context.go('/');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menghapus tiket')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TicketProvider>();
    final ticket = provider.findById(widget.ticketId);

    if (ticket == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Tiket')),
        body: const EmptyStateView(
          title: 'Tiket tidak ditemukan',
          subtitle: 'Data tiket mungkin telah dihapus.',
          icon: Icons.search_off,
        ),
      );
    }

    if (_techController.text.isEmpty &&
        ticket.technician != null &&
        ticket.technician!.isNotEmpty) {
      _techController.text = ticket.technician!;
    }

    final overdue = ticket.isOverdue();

    return Scaffold(
      appBar: AppBar(
        title: Text('Tiket #${ticket.id}'),
        actions: [
          IconButton(
            tooltip: 'Edit Tiket',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push('/ticket/${ticket.id}/edit'),
          ),
          IconButton(
            tooltip: 'Hapus Tiket',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _confirmDelete(ticket),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              PriorityBadge(priority: ticket.priority),
              StatusBadge(status: ticket.status),
              if (overdue) const OverdueBadge(),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            ticket.title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            ticket.description,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          if (ticket.imagePath != null && ticket.imagePath!.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text(
              'Lampiran Foto Masalah',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            SafeImagePreview(imagePath: ticket.imagePath, height: 220),
          ],
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  _infoRow('Pelapor', ticket.reporter),
                  const Divider(),
                  _infoRow('Kategori', ticket.category),
                  const Divider(),
                  _infoRow('Dibuat pada', _dateFormat.format(ticket.createdAt)),
                  const Divider(),
                  _infoRow(
                    'Batas SLA',
                    _dateFormat.format(ticket.slaDeadline),
                    valueColor: overdue ? Colors.red.shade700 : null,
                  ),
                  if (ticket.completedAt != null) ...[
                    const Divider(),
                    _infoRow(
                      'Selesai pada',
                      _dateFormat.format(ticket.completedAt!),
                    ),
                    const Divider(),
                    _infoRow(
                      'Ketepatan SLA',
                      ticket.isCompletedOnTime ? 'Tepat Waktu' : 'Terlambat',
                      valueColor: ticket.isCompletedOnTime
                          ? Colors.green.shade700
                          : Colors.red.shade700,
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Form(
                key: _techFormKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Penugasan Teknisi',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _techController,
                      decoration: const InputDecoration(
                        labelText: 'Nama Teknisi',
                        hintText: 'Contoh: Budi Santoso',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.engineering_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Nama teknisi tidak boleh kosong';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => _assignTechnician(ticket),
                        icon: const Icon(Icons.person_add_alt_1),
                        label: const Text('Simpan Penugasan Teknisi'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ubah Status Tiket',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  SegmentedButton<TicketStatus>(
                    segments: TicketStatus.values
                        .map(
                          (s) => ButtonSegment<TicketStatus>(
                            value: s,
                            label: Text(s.label),
                          ),
                        )
                        .toList(),
                    selected: {ticket.status},
                    onSelectionChanged: (selection) {
                      if (selection.isNotEmpty) {
                        _changeStatus(ticket, selection.first);
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: Colors.grey.shade700)),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: valueColor,
            ),
          ),
        ),
      ],
    );
  }
}
