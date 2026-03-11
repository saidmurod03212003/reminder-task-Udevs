import 'package:calendar/data/datasources/database_helper.dart';
import 'package:calendar/data/models/event_model.dart';

abstract class LocalDataSource {
  Future<List<EventModel>> getEventsForMonth(int year, int month);
  Future<List<EventModel>> getEventsForDate(DateTime date);
  Future<void> addEvent(EventModel event);
  Future<void> updateEvent(EventModel event);
  Future<void> deleteEvent(int id);
}

class LocalDataSourceImpl implements LocalDataSource {
  final DatabaseHelper databaseHelper;

  LocalDataSourceImpl(this.databaseHelper);

  @override
  Future<void> addEvent(EventModel event) async {
    final db = await databaseHelper.database;
    await db.insert('events', event.toJson());
  }

  @override
  Future<void> deleteEvent(int id) async {
    final db = await databaseHelper.database;
    await db.delete('events', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<List<EventModel>> getEventsForDate(DateTime date) async {
    final db = await databaseHelper.database;
    final dateString = DateTime(date.year, date.month, date.day).toIso8601String();
    final List<Map<String, dynamic>> maps = await db.query(
      'events',
      where: 'date = ?',
      whereArgs: [dateString],
      orderBy: 'startTime ASC',
    );
    return List.generate(maps.length, (i) {
      return EventModel.fromJson(maps[i]);
    });
  }

  @override
  Future<List<EventModel>> getEventsForMonth(int year, int month) async {
    final db = await databaseHelper.database;
    final startOfMonth = DateTime(year, month, 1).toIso8601String();

    final lastDay = DateTime(year, month + 1, 0).day;
    final endOfMonth = DateTime(year, month, lastDay, 23, 59, 59).toIso8601String();

    final List<Map<String, dynamic>> maps = await db.query(
      'events',
      where: 'date >= ? AND date <= ?',
      whereArgs: [startOfMonth, endOfMonth],
      orderBy: 'startTime ASC',
    );
    return List.generate(maps.length, (i) {
      return EventModel.fromJson(maps[i]);
    });
  }

  @override
  Future<void> updateEvent(EventModel event) async {
    final db = await databaseHelper.database;
    await db.update(
      'events',
      event.toJson(),
      where: 'id = ?',
      whereArgs: [event.id],
    );
  }
}
