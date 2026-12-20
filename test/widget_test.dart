import 'package:flutter_test/flutter_test.dart';
import 'package:helpdesk_keluhan_it/logic/sla_rules.dart';
import 'package:helpdesk_keluhan_it/models/ticket_model.dart';

void main() {
  test('TicketModel fromMap dan toMap menjaga data dengan konsisten', () {
    final now = DateTime(2026, 12, 11, 9, 0);
    final ticket = TicketModel(
      id: 1,
      reporter: 'Siti',
      title: 'Email tidak bisa login',
      description: 'Muncul error password salah padahal sudah benar',
      category: 'Akun/Email',
      priority: TicketPriority.sedang,
      status: TicketStatus.baru,
      technician: 'Budi',
      createdAt: now,
    );

    final map = ticket.toMap();
    final restored = TicketModel.fromMap(map);

    expect(restored.id, 1);
    expect(restored.reporter, 'Siti');
    expect(restored.priority, TicketPriority.sedang);
    expect(restored.status, TicketStatus.baru);
    expect(restored.technician, 'Budi');
    expect(restored.createdAt, now);
  });
}
