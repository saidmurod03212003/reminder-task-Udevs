import 'package:calendar/domain/entities/event.dart';
import 'package:calendar/domain/repositories/event_repository.dart';

class GetEventsForMonth {
  final EventRepository repository;
  GetEventsForMonth(this.repository);

  Future<List<EventEntity>> call(int year, int month) {
    return repository.getEventsForMonth(year, month);
  }
}

class GetEventsForDate {
  final EventRepository repository;
  GetEventsForDate(this.repository);

  Future<List<EventEntity>> call(DateTime date) {
    return repository.getEventsForDate(date);
  }
}

class AddEvent {
  final EventRepository repository;
  AddEvent(this.repository);

  Future<void> call(EventEntity event) {
    return repository.addEvent(event);
  }
}

class UpdateEvent {
  final EventRepository repository;
  UpdateEvent(this.repository);

  Future<void> call(EventEntity event) {
    return repository.updateEvent(event);
  }
}

class DeleteEvent {
  final EventRepository repository;
  DeleteEvent(this.repository);

  Future<void> call(int id) {
    return repository.deleteEvent(id);
  }
}
