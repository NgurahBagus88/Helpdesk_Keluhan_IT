import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../logic/sla_rules.dart';
import '../models/ticket_model.dart';
import '../services/ticket_provider.dart';
import '../widgets/ticket_badges.dart';

class TicketFormScreen extends StatefulWidget {
  const TicketFormScreen({super.key, this.ticketId});

  final int? ticketId;

  @override
  State<TicketFormScreen> createState() => _TicketFormScreenState();
}

class _TicketFormScreenState extends State<TicketFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _reporterController = TextEditingController();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _technicianController = TextEditingController();

  String _selectedCategory = SlaRules.defaultCategories.first;
  TicketPriority _selectedPriority = TicketPriority.sedang;
  String? _imagePath;
  bool _isSaving = false;
  TicketModel? _editingTicket;

  bool get _isEditMode => widget.ticketId != null;

  @override
  void initState() {
    super.initState();
    if (_isEditMode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final ticket = context.read<TicketProvider>().findById(widget.ticketId!);
        if (ticket != null && mounted) {
          setState(() {
            _editingTicket = ticket;
            _reporterController.text = ticket.reporter;
            _titleController.text = ticket.title;
            _descriptionController.text = ticket.description;
            _technicianController.text = ticket.technician ?? '';
            _selectedCategory = SlaRules.defaultCategories.contains(ticket.category)
                ? ticket.category
                : SlaRules.defaultCategories.first;
            _selectedPriority = ticket.priority;
            _imagePath = ticket.imagePath;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _reporterController.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    _technicianController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 1280,
        imageQuality: 80,
      );
      if (picked != null && mounted) {
        setState(() => _imagePath = picked.path);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Tidak dapat mengakses gambar/izin ditolak: $e'),
        ),
      );
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final provider = context.read<TicketProvider>();
    bool success;

    if (_isEditMode && _editingTicket != null) {
      final updated = _editingTicket!.copyWith(
        reporter: _reporterController.text.trim(),
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _selectedCategory,
        priority: _selectedPriority,
        technician: _technicianController.text.trim().isEmpty
            ? null
            : _technicianController.text.trim(),
        clearTechnician: _technicianController.text.trim().isEmpty,
        imagePath: _imagePath,
        clearImagePath: _imagePath == null,
      );
      success = await provider.updateTicket(updated);
    } else {
      success = await provider.createTicket(
        reporter: _reporterController.text,
        title: _titleController.text,
        description: _descriptionController.text,
        category: _selectedCategory,
        priority: _selectedPriority,
        technician: _technicianController.text,
        imagePath: _imagePath,
      );
    }

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (success) {
      context.pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Gagal menyimpan tiket'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Edit Tiket' : 'Buat Tiket Keluhan'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _reporterController,
              decoration: const InputDecoration(
                labelText: 'Nama Pelapor *',
                hintText: 'Contoh: Andi (Divisi Keuangan)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Nama pelapor wajib diisi';
                }
                if (value.trim().length < 2) {
                  return 'Nama pelapor minimal 2 karakter';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Judul Keluhan *',
                hintText: 'Contoh: WiFi Ruang Rapat Tidak Terhubung',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.title),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Judul keluhan wajib diisi';
                }
                if (value.trim().length < 5) {
                  return 'Judul keluhan minimal 5 karakter';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              decoration: const InputDecoration(
                labelText: 'Kategori *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: SlaRules.defaultCategories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _selectedCategory = value);
              },
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<TicketPriority>(
              initialValue: _selectedPriority,
              decoration: const InputDecoration(
                labelText: 'Prioritas (Menentukan SLA) *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.flag_outlined),
              ),
              items: TicketPriority.values.map((p) {
                final hours = SlaRules.getSlaDuration(p).inHours;
                return DropdownMenuItem(
                  value: p,
                  child: Text('${p.label} (SLA +$hours jam)'),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) setState(() => _selectedPriority = value);
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _descriptionController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Deskripsi Masalah *',
                hintText: 'Jelaskan detail kendala yang dialami...',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Deskripsi masalah wajib diisi';
                }
                if (value.trim().length < 10) {
                  return 'Deskripsi minimal 10 karakter agar mudah ditangani';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _technicianController,
              decoration: const InputDecoration(
                labelText: 'Teknisi (Opsional)',
                hintText: 'Kosongkan jika belum ditugaskan',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.engineering_outlined),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Lampiran Foto Masalah (Opsional)',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (_imagePath != null) ...[
              SafeImagePreview(imagePath: _imagePath, height: 180),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => setState(() => _imagePath = null),
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                label: const Text('Hapus Foto'),
              ),
            ] else
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickImage(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('Galeri'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickImage(ImageSource.camera),
                      icon: const Icon(Icons.camera_alt_outlined),
                      label: const Text('Kamera'),
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 24),
            SizedBox(
              height: 48,
              child: FilledButton.icon(
                onPressed: _isSaving ? null : _submit,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(_isEditMode ? 'Simpan Perubahan' : 'Kirim Tiket'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
