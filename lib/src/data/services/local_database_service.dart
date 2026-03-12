import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../domain/models/models.dart';

class LocalDatabaseService {
  Database? _database;

  Future<Database> _open() async {
    if (_database != null) return _database!;
    final path = p.join(await getDatabasesPath(), 'krishimandal.db');
    return _database = await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE chat_messages('
          'id TEXT PRIMARY KEY, text TEXT NOT NULL, is_user INTEGER NOT NULL, '
          'created_at TEXT NOT NULL)',
        );
        await _createPilotTables(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) await _createPilotTables(db);
      },
    );
  }

  Future<void> _createPilotTables(Database db) async {
    await db.execute(
      'CREATE TABLE IF NOT EXISTS pilot_cache('
      'kind TEXT NOT NULL, id TEXT NOT NULL, payload TEXT NOT NULL, '
      'updated_at TEXT NOT NULL, PRIMARY KEY(kind, id))',
    );
    await db.execute(
      'CREATE TABLE IF NOT EXISTS sync_outbox('
      'id TEXT PRIMARY KEY, type TEXT NOT NULL, payload TEXT NOT NULL, '
      'created_at TEXT NOT NULL, attempts INTEGER NOT NULL, '
      'status TEXT NOT NULL)',
    );
  }

  Future<List<ChatMessage>> loadMessages() async {
    try {
      final db = await _open();
      final rows = await db.query('chat_messages', orderBy: 'created_at ASC');
      return rows
          .map(
            (row) => ChatMessage(
              id: row['id']! as String,
              text: row['text']! as String,
              isUser: row['is_user'] == 1,
              createdAt: DateTime.parse(row['created_at']! as String),
            ),
          )
          .toList();
    } catch (_) {
      return <ChatMessage>[];
    }
  }

  Future<void> saveMessage(ChatMessage message) async {
    try {
      final db = await _open();
      await db.insert('chat_messages', {
        'id': message.id,
        'text': message.text,
        'is_user': message.isUser ? 1 : 0,
        'created_at': message.createdAt.toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    } catch (_) {
      // Chat remains usable in memory if local persistence is unavailable.
    }
  }

  Future<void> clearMessages() async {
    try {
      final db = await _open();
      await db.delete('chat_messages');
    } catch (_) {}
  }

  Future<List<T>> loadCached<T>(
    String kind,
    T Function(Map<String, dynamic>) fromJson,
  ) async {
    try {
      final db = await _open();
      final rows = await db.query(
        'pilot_cache',
        where: 'kind = ?',
        whereArgs: <Object?>[kind],
        orderBy: 'updated_at DESC',
      );
      return rows
          .map(
            (row) => fromJson(
              jsonDecode(row['payload']! as String) as Map<String, dynamic>,
            ),
          )
          .toList();
    } catch (_) {
      return <T>[];
    }
  }

  Future<void> saveCached(
    String kind,
    String id,
    Map<String, dynamic> payload,
  ) async {
    try {
      final db = await _open();
      await db.insert('pilot_cache', {
        'kind': kind,
        'id': id,
        'payload': jsonEncode(payload),
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    } catch (_) {}
  }

  Future<void> saveAllCached(
    String kind,
    Iterable<MapEntry<String, Map<String, dynamic>>> items,
  ) async {
    for (final item in items) {
      await saveCached(kind, item.key, item.value);
    }
  }

  Future<void> enqueue(SyncOperation operation) async {
    try {
      final db = await _open();
      await db.insert('sync_outbox', {
        'id': operation.id,
        'type': operation.type,
        'payload': jsonEncode(operation.payload),
        'created_at': operation.createdAt.toIso8601String(),
        'attempts': operation.attempts,
        'status': operation.status,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    } catch (_) {}
  }

  Future<List<SyncOperation>> loadOutbox() async {
    try {
      final db = await _open();
      final rows = await db.query('sync_outbox', orderBy: 'created_at ASC');
      return rows
          .map(
            (row) => SyncOperation(
              id: row['id']! as String,
              type: row['type']! as String,
              payload:
                  jsonDecode(row['payload']! as String) as Map<String, dynamic>,
              createdAt: DateTime.parse(row['created_at']! as String),
              attempts: row['attempts']! as int,
              status: row['status']! as String,
            ),
          )
          .toList();
    } catch (_) {
      return <SyncOperation>[];
    }
  }

  Future<void> removeOutbox(String id) async {
    try {
      final db = await _open();
      await db.delete('sync_outbox', where: 'id = ?', whereArgs: <Object?>[id]);
    } catch (_) {}
  }
}
