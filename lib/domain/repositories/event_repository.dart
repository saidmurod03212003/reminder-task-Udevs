import 'package:calendar/domain/entities/event.dart';

abstract class EventRepository {
  Future<List<EventEntity>> getEventsForMonth(int year, int month);
  Future<List<EventEntity>> getEventsForDate(DateTime date);
  Future<void> addEvent(EventEntity event);
  Future<void> updateEvent(EventEntity event);
  Future<void> deleteEvent(int id);
}
