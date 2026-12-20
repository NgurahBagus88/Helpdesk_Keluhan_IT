import 'package:flutter/foundation.dart';

import '../logic/sla_rules.dart';
import '../models/ticket_model.dart';
import 'database_service.dart';

class TicketProvider extends ChangeNotifier {
  TicketProvider({DatabaseService? databaseService})
      : _db = databaseService ?? DatabaseService.instance;

  final DatabaseService _db;

  List<TicketModel> _tickets = [];
  bool _isLoading = false;
  String? _errorMessage;

  /// Daftar tiket diurutkan berdasarkan batas waktu SLA paling dekat terlebih dahulu.
  List<TicketModel> get tickets {
    final sorted = List<TicketModel>.from(_tickets);
    sorted.sort((a, b) => a.slaDeadline.compareTo(b.slaDeadline));
    return sorted;
  }

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  int get totalTickets => _tickets.length;

  List<TicketModel> get completedTickets =>
      _tickets.where((t) => t.status == TicketStatus.selesai).toList();

  int get totalCompletedCount => completedTickets.length;

  int get onTimeCompletedCount =>
      completedTickets.where((t) => t.isCompletedOnTime).length;

  int get lateCompletedCount => totalCompletedCount - onTimeCompletedCount;

  int get activeOverdueCount =>
      _tickets.where((t) => t.isOverdue()).length;

  double get onTimePercentage => SlaRules.calculateOnTimePercentage(
        onTimeCount: onTimeCompletedCount,
        totalCompleted: totalCompletedCount,
      );

  TicketModel? findById(int id) {
    for (final ticket in _tickets) {
      if (ticket.id == id) return ticket;
    }
    return null;
  }

  Future<void> loadTickets() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _tickets = await _db.getAllTickets();
    } catch (e) {
      _errorMessage = 'Gagal memuat data tiket: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createTicket({
    required String reporter,
    required String title,
    required String description,
    required String category,
    required TicketPriority priority,
    String? technician,
    String? imagePath,
    DateTime? createdAt,
  }) async {
    _errorMessage = null;
    try {
      final newTicket = TicketModel(
        reporter: reporter.trim(),
        title: title.trim(),
        description: description.trim(),
        category: category,
        priority: priority,
        status: TicketStatus.baru,
        technician:
            technician?.trim().isEmpty == true ? null : technician?.trim(),
        createdAt: createdAt ?? DateTime.now(),
        imagePath: imagePath,
      );
      final id = await _db.insertTicket(newTicket);
      _tickets.add(newTicket.copyWith(id: id));
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menyimpan tiket baru: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateTicket(TicketModel updated) async {
    _errorMessage = null;
    try {
      await _db.updateTicket(updated);
      final idx = _tickets.indexWhere((t) => t.id == updated.id);
      if (idx != -1) {
        _tickets[idx] = updated;
      }
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal memperbarui tiket: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> assignTechnician(int ticketId, String technician) async {
    final existing = findById(ticketId);
    if (existing == null) return false;
    final cleanTech = technician.trim();
    final updated = existing.copyWith(
      technician: cleanTech.isEmpty ? null : cleanTech,
      clearTechnician: cleanTech.isEmpty,
    );
    return updateTicket(updated);
  }

  Future<bool> updateStatus(
    int ticketId,
    TicketStatus newStatus, {
    DateTime? completedAt,
  }) async {
    final existing = findById(ticketId);
    if (existing == null) return false;

    final updated = existing.copyWith(
      status: newStatus,
      completedAt: newStatus == TicketStatus.selesai
          ? (completedAt ?? existing.completedAt ?? DateTime.now())
          : null,
      clearCompletedAt: newStatus != TicketStatus.selesai,
    );
    return updateTicket(updated);
  }

  Future<bool> deleteTicket(int ticketId) async {
    _errorMessage = null;
    try {
      await _db.deleteTicket(ticketId);
      _tickets.removeWhere((t) => t.id == ticketId);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menghapus tiket: $e';
      notifyListeners();
      return false;
    }
  }
}
