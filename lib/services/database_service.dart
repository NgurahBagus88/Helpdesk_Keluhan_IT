import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/ticket_model.dart';

class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  static const String _dbName = 'helpdesk_sla.db';
  static const int _dbVersion = 1;
  static const String _tableTickets = 'tickets';

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, _dbName);
    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_tableTickets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        reporter TEXT NOT NULL,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        category TEXT NOT NULL,
        priority TEXT NOT NULL,
        status TEXT NOT NULL,
        technician TEXT,
        created_at TEXT NOT NULL,
        completed_at TEXT,
        image_path TEXT
      )
    ''');
  }

  Future<int> insertTicket(TicketModel ticket) async {
    final db = await database;
    return db.insert(
      _tableTickets,
      ticket.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<TicketModel>> getAllTickets() async {
    final db = await database;
    final maps = await db.query(_tableTickets);
    return maps.map(TicketModel.fromMap).toList();
  }

  Future<TicketModel?> getTicketById(int id) async {
    final db = await database;
    final maps = await db.query(
      _tableTickets,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return TicketModel.fromMap(maps.first);
  }

  Future<int> updateTicket(TicketModel ticket) async {
    if (ticket.id == null) {
      throw ArgumentError('Ticket ID cannot be null when updating');
    }
    final db = await database;
    return db.update(
      _tableTickets,
      ticket.toMap(),
      where: 'id = ?',
      whereArgs: [ticket.id],
    );
  }

  Future<int> deleteTicket(int id) async {
    final db = await database;
    return db.delete(
      _tableTickets,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
