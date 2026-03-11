import 'package:calendar/data/datasources/local_data_source.dart';
import 'package:calendar/data/models/event_model.dart';
import 'package:calendar/domain/entities/event.dart';
import 'package:calendar/domain/repositories/event_repository.dart';

class EventRepositoryImpl implements EventRepository {
  final LocalDataSource localDataSource;

  EventRepositoryImpl(this.localDataSource);

  @override
  Future<void> addEvent(EventEntity event) async {
    await localDataSource.addEvent(EventModel.fromEntity(event));
  }

  @override
  Future<void> deleteEvent(int id) async {
    await localDataSource.deleteEvent(id);
  }

  @override
  Future<List<EventEntity>> getEventsForDate(DateTime date) async {
    return await localDataSource.getEventsForDate(date);
  }

  @override
  Future<List<EventEntity>> getEventsForMonth(int year, int month) async {
    return await localDataSource.getEventsForMonth(year, month);
  }

  @override
  Future<void> updateEvent(EventEntity event) async {
    await localDataSource.updateEvent(EventModel.fromEntity(event));
  }
}
