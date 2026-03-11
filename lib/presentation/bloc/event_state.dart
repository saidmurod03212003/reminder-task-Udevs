import 'package:equatable/equatable.dart';
import 'package:calendar/domain/entities/event.dart';

abstract class EventState extends Equatable {
  const EventState();

  @override
  List<Object> get props => [];
}

class EventInitial extends EventState {}

class EventLoading extends EventState {}

class EventLoaded extends EventState {
  final List<EventEntity> events;
  final DateTime date;

  const EventLoaded(this.events, this.date);

  @override
  List<Object> get props => [events, date];
}

class EventError extends EventState {
  final String message;

  const EventError(this.message);

  @override
  List<Object> get props => [message];
}
