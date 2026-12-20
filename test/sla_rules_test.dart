import 'package:flutter_test/flutter_test.dart';
import 'package:helpdesk_keluhan_it/logic/sla_rules.dart';
import 'package:helpdesk_keluhan_it/models/ticket_model.dart';

void main() {
  group('SlaRules - Perhitungan Batas Waktu & Status Terlambat', () {
    test(
      '1. Prioritas Tinggi dibuat jam 08.00 -> SLA 12.00; dicek jam 12.01 belum selesai -> Terlambat',
      () {
        final createdAt = DateTime(2026, 12, 4, 8, 0);
        final deadline = SlaRules.calculateDeadline(
          createdAt,
          TicketPriority.tinggi,
        );

        expect(deadline, DateTime(2026, 12, 4, 12, 0));

        // Tepat pada batas waktu (12.00) belum terlambat
        expect(
          SlaRules.isOverdue(
            status: TicketStatus.baru,
            deadline: deadline,
            now: DateTime(2026, 12, 4, 12, 0),
          ),
          isFalse,
        );

        // Lewat 1 menit (12.01) dan belum selesai -> Terlambat
        expect(
          SlaRules.isOverdue(
            status: TicketStatus.dikerjakan,
            deadline: deadline,
            now: DateTime(2026, 12, 4, 12, 1),
          ),
          isTrue,
        );
      },
    );

    test(
      '2. Prioritas Rendah dibuat Jumat 4 Des 2026 jam 10.00 -> SLA Senin 7 Des 2026 jam 10.00 (72 jam)',
      () {
        final createdAt = DateTime(2026, 12, 4, 10, 0);
        final deadline = SlaRules.calculateDeadline(
          createdAt,
          TicketPriority.rendah,
        );

        expect(deadline, DateTime(2026, 12, 7, 10, 0));
      },
    );

    test(
      '3. Dari 3 tiket selesai, 2 tepat waktu -> persentase tepat waktu 66.7%',
      () {
        final percentage = SlaRules.calculateOnTimePercentage(
          onTimeCount: 2,
          totalCompleted: 3,
        );

        expect(percentage, 66.7);
      },
    );

    test('4. Prioritas Sedang memiliki batas waktu +24 jam dari createdAt', () {
      final createdAt = DateTime(2026, 12, 10, 14, 30);
      final deadline = SlaRules.calculateDeadline(
        createdAt,
        TicketPriority.sedang,
      );

      expect(deadline, DateTime(2026, 12, 11, 14, 30));
    });

    test(
      '5. Tiket selesai tepat pada atau sebelum SLA dihitung tepat waktu, setelah SLA tidak tepat waktu',
      () {
        final createdAt = DateTime(2026, 12, 10, 8, 0);

        final onTimeTicket = TicketModel(
          reporter: 'Andi',
          title: 'Printer macet',
          description: 'Kertas tersangkut di printer lantai 2',
          category: 'Hardware',
          priority: TicketPriority.tinggi, // SLA 12:00
          status: TicketStatus.selesai,
          createdAt: createdAt,
          completedAt: DateTime(2026, 12, 10, 12, 0),
        );

        final lateTicket = onTimeTicket.copyWith(
          completedAt: DateTime(2026, 12, 10, 12, 1),
        );

        expect(onTimeTicket.isCompletedOnTime, isTrue);
        expect(lateTicket.isCompletedOnTime, isFalse);
      },
    );

    test('6. Jika 0 tiket selesai, persentase tepat waktu mengembalikan 0.0 tanpa error', () {
      final percentage = SlaRules.calculateOnTimePercentage(
        onTimeCount: 0,
        totalCompleted: 0,
      );

      expect(percentage, 0.0);
    });
  });
}
