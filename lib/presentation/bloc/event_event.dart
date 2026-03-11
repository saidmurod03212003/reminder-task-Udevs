import 'package:equatable/equatable.dart';
import 'package:calendar/domain/entities/event.dart';

abstract class EventEvent extends Equatable {
  const EventEvent();

  @override
  List<Object> get props => [];
}

class LoadMonthEvents extends EventEvent {
  final int year;
  final int month;

  const LoadMonthEvents(this.year, this.month);

  @override
  List<Object> get props => [year, month];
}

class LoadDateEvents extends EventEvent {
  final DateTime date;

  const LoadDateEvents(this.date);

  @override
  List<Object> get props => [date];
}

class AddEventEvent extends EventEvent {
  final EventEntity event;

  const AddEventEvent(this.event);

  @override
  List<Object> get props => [event];
}

class UpdateEventEvent extends EventEvent {
  final EventEntity event;

  const UpdateEventEvent(this.event);

  @override
  List<Object> get props => [event];
}

class DeleteEventEvent extends EventEvent {
  final int id;
  final DateTime currentDate;

  const DeleteEventEvent(this.id, this.currentDate);

  @override
  List<Object> get props => [id, currentDate];
}
