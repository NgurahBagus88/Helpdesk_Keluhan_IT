import '../logic/sla_rules.dart';

class TicketModel {
  const TicketModel({
    this.id,
    required this.reporter,
    required this.title,
    required this.description,
    required this.category,
    required this.priority,
    required this.status,
    this.technician,
    required this.createdAt,
    this.completedAt,
    this.imagePath,
  });

  final int? id;
  final String reporter;
  final String title;
  final String description;
  final String category;
  final TicketPriority priority;
  final TicketStatus status;
  final String? technician;
  final DateTime createdAt;
  final DateTime? completedAt;
  final String? imagePath;

  /// Batas waktu SLA berdasarkan [createdAt] dan [priority].
  DateTime get slaDeadline => SlaRules.calculateDeadline(createdAt, priority);

  /// Apakah tiket terlambat pada waktu [now] (default: DateTime.now()).
  bool isOverdue([DateTime? now]) => SlaRules.isOverdue(
        status: status,
        deadline: slaDeadline,
        now: now,
      );

  /// Apakah tiket diselesaikan tepat waktu (<= slaDeadline).
  bool get isCompletedOnTime => SlaRules.isCompletedOnTime(
        status: status,
        deadline: slaDeadline,
        completedAt: completedAt,
      );

  TicketModel copyWith({
    int? id,
    String? reporter,
    String? title,
    String? description,
    String? category,
    TicketPriority? priority,
    TicketStatus? status,
    String? technician,
    bool clearTechnician = false,
    DateTime? createdAt,
    DateTime? completedAt,
    bool clearCompletedAt = false,
    String? imagePath,
    bool clearImagePath = false,
  }) {
    return TicketModel(
      id: id ?? this.id,
      reporter: reporter ?? this.reporter,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      technician: clearTechnician ? null : (technician ?? this.technician),
      createdAt: createdAt ?? this.createdAt,
      completedAt:
          clearCompletedAt ? null : (completedAt ?? this.completedAt),
      imagePath: clearImagePath ? null : (imagePath ?? this.imagePath),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'reporter': reporter,
      'title': title,
      'description': description,
      'category': category,
      'priority': priority.label,
      'status': status.label,
      'technician': technician,
      'created_at': createdAt.toIso8601String(),
      'completed_at': completedAt?.toIso8601String(),
      'image_path': imagePath,
    };
  }

  factory TicketModel.fromMap(Map<String, dynamic> map) {
    return TicketModel(
      id: map['id'] as int?,
      reporter: map['reporter'] as String,
      title: map['title'] as String,
      description: map['description'] as String,
      category: map['category'] as String,
      priority: TicketPriority.fromLabel(map['priority'] as String),
      status: TicketStatus.fromLabel(map['status'] as String),
      technician: map['technician'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      completedAt: map['completed_at'] != null
          ? DateTime.parse(map['completed_at'] as String)
          : null,
      imagePath: map['image_path'] as String?,
    );
  }

  Map<String, dynamic> toJson() => toMap();

  factory TicketModel.fromJson(Map<String, dynamic> json) =>
      TicketModel.fromMap(json);
}
