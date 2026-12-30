
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/sensor.dart';
import '../models/laporan.dart';

class LocalDb {
  static final LocalDb instance = LocalDb._();

  LocalDb._();

  Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;

    final path = kIsWeb
        ? 'agrisense.db'
        : p.join(await getDatabasesPath(), 'agrisense.db');

    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (d, v) async {
        await d.execute(
          'CREATE TABLE session (id INTEGER PRIMARY KEY, token TEXT, user_json TEXT)',
        );
        await d.execute(
          'CREATE TABLE settings (key TEXT PRIMARY KEY, value TEXT)',
        );
        await d.execute(
          'CREATE TABLE sensor (id INTEGER PRIMARY KEY, json TEXT NOT NULL)',
        );
        await d.execute(
          'CREATE TABLE laporan (id INTEGER PRIMARY KEY, user_id INTEGER, json TEXT NOT NULL)',
        );
      },
    );

    return _db!;
  }

  Future<void> saveSession(
    String token,
    Map<String, dynamic> user,
  ) async {
    final d = await db;
    await d.insert(
      'session',
      {
        'id': 1,
        'token': token,
        'user_json': jsonEncode(user),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, dynamic>?> getSession() async {
    final rows = await (await db).query(
      'session',
      where: 'id=1',
    );

    if (rows.isEmpty) return null;

    return {
      'token': rows.first['token'],
      'user': jsonDecode(rows.first['user_json'] as String),
    };
  }

  Future<void> clearSession() async {
    await (await db).delete('session');
  }

  Future<void> saveSensors(List<Sensor> sensors) async {
    final d = await db;
    final b = d.batch();

    b.delete('sensor');

    for (final s in sensors) {
      b.insert('sensor', {
        'id': s.id,
        'json': jsonEncode(s.toJson()),
      });
    }

    await b.commit(noResult: true);
  }

  Future<List<Sensor>> getSensors() async {
    final rows = await (await db).query(
      'sensor',
      orderBy: 'id DESC',
    );

    return rows
        .map((r) => Sensor.fromJson(
              jsonDecode(r['json'] as String),
            ))
        .toList();
  }

  Future<void> saveReports(List<Laporan> reports) async {
    final d = await db;
    final b = d.batch();

    b.delete('laporan');

    for (final r in reports) {
      b.insert('laporan', {
        'id': r.id,
        'user_id': r.userId,
        'json': jsonEncode(r.toJson()),
      });
    }

    await b.commit(noResult: true);
  }

  Future<List<Laporan>> getReports() async {
    final rows = await (await db).query(
      'laporan',
      orderBy: 'id DESC',
    );

    return rows
        .map((r) => Laporan.fromJson(
              jsonDecode(r['json'] as String),
            ))
        .toList();
  }

  Future<void> clearUserData() async {
    final d = await db;
    await d.delete('laporan');
  }

  Future<void> setTheme(bool dark) async {
    await (await db).insert(
      'settings',
      {
        'key': 'dark',
        'value': dark ? '1' : '0',
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<bool> getTheme() async {
    final rows = await (await db).query(
      'settings',
      where: 'key=?',
      whereArgs: ['dark'],
    );

    return rows.isNotEmpty && rows.first['value'] == '1';
  }
}
