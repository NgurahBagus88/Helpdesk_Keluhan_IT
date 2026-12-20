// Aturan bisnis SLA murni (Pure Dart, tanpa dependensi Flutter widget).
// Konstanta durasi SLA dan fungsi perhitungan dipusatkan di berkas ini
// agar mudah diuji dan mudah disesuaikan saat demo/tanya jawab.

enum TicketPriority {
  tinggi('Tinggi'),
  sedang('Sedang'),
  rendah('Rendah');

  const TicketPriority(this.label);
  final String label;

  static TicketPriority fromLabel(String value) {
    return TicketPriority.values.firstWhere(
      (e) => e.label.toLowerCase() == value.toLowerCase(),
      orElse: () => TicketPriority.sedang,
    );
  }
}

enum TicketStatus {
  baru('Baru'),
  dikerjakan('Dikerjakan'),
  selesai('Selesai');

  const TicketStatus(this.label);
  final String label;

  static TicketStatus fromLabel(String value) {
    return TicketStatus.values.firstWhere(
      (e) => e.label.toLowerCase() == value.toLowerCase(),
      orElse: () => TicketStatus.baru,
    );
  }
}

class SlaRules {
  SlaRules._();

  /// Durasi batas waktu (SLA) berdasarkan prioritas tiket.
  static const Map<TicketPriority, Duration> slaDurations = {
    TicketPriority.tinggi: Duration(hours: 4),
    TicketPriority.sedang: Duration(hours: 24),
    TicketPriority.rendah: Duration(hours: 72),
  };

  /// Daftar kategori keluhan IT yang tersedia.
  static const List<String> defaultCategories = [
    'Hardware',
    'Software',
    'Jaringan',
    'Akun/Email',
    'Lainnya',
  ];

  /// Mengambil durasi SLA untuk prioritas tertentu.
  static Duration getSlaDuration(TicketPriority priority) {
    return slaDurations[priority] ?? const Duration(hours: 24);
  }

  /// Menghitung batas waktu SLA dari waktu pembuatan [createdAt] dan [priority].
  static DateTime calculateDeadline(
    DateTime createdAt,
    TicketPriority priority,
  ) {
    return createdAt.add(getSlaDuration(priority));
  }

  /// Menentukan apakah tiket berstatus Terlambat pada waktu [now].
  /// Tiket terlambat jika status belum Selesai dan [now] > [deadline].
  /// Jika [now] sama dengan [deadline], belum dianggap terlambat.
  static bool isOverdue({
    required TicketStatus status,
    required DateTime deadline,
    DateTime? now,
  }) {
    if (status == TicketStatus.selesai) return false;
    final checkTime = now ?? DateTime.now();
    return checkTime.isAfter(deadline);
  }

  /// Menentukan apakah tiket yang sudah Selesai diselesaikan tepat waktu.
  /// Tepat waktu jika status Selesai dan [completedAt] <= [deadline].
  static bool isCompletedOnTime({
    required TicketStatus status,
    required DateTime deadline,
    DateTime? completedAt,
  }) {
    if (status != TicketStatus.selesai || completedAt == null) return false;
    return !completedAt.isAfter(deadline);
  }

  /// Menghitung persentase ketepatan waktu (dibulatkan 1 angka di belakang koma).
  /// Mengembalikan 0.0 jika [totalCompleted] == 0 untuk menghindari pembagian nol.
  static double calculateOnTimePercentage({
    required int onTimeCount,
    required int totalCompleted,
  }) {
    if (totalCompleted <= 0) return 0.0;
    final percentage = (onTimeCount / totalCompleted) * 100.0;
    return double.parse(percentage.toStringAsFixed(1));
  }
}
