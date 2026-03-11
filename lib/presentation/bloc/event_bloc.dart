import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:calendar/domain/usecases/event_usecases.dart';
import 'package:calendar/presentation/bloc/event_event.dart';
import 'package:calendar/presentation/bloc/event_state.dart';

class EventBloc extends Bloc<EventEvent, EventState> {
  final GetEventsForMonth getEventsForMonth;
  final GetEventsForDate getEventsForDate;
  final AddEvent addEvent;
  final UpdateEvent updateEvent;
  final DeleteEvent deleteEvent;

  EventBloc({
    required this.getEventsForMonth,
    required this.getEventsForDate,
    required this.addEvent,
    required this.updateEvent,
    required this.deleteEvent,
  }) : super(EventInitial()) {
    on<LoadMonthEvents>(_onLoadMonthEvents);
    on<LoadDateEvents>(_onLoadDateEvents);
    on<AddEventEvent>(_onAddEventEvent);
    on<UpdateEventEvent>(_onUpdateEventEvent);
    on<DeleteEventEvent>(_onDeleteEventEvent);
  }

  Future<void> _onLoadMonthEvents(LoadMonthEvents event, Emitter<EventState> emit) async {
    emit(EventLoading());
    try {
      final events = await getEventsForMonth(event.year, event.month);
      emit(EventLoaded(events, DateTime(event.year, event.month, 1)));
    } catch (e) {
      emit(EventError(e.toString()));
    }
  }

  Future<void> _onLoadDateEvents(LoadDateEvents event, Emitter<EventState> emit) async {
    emit(EventLoading());
    try {
      final events = await getEventsForDate(event.date);
      emit(EventLoaded(events, event.date));
    } catch (e) {
      emit(EventError(e.toString()));
    }
  }

  Future<void> _onAddEventEvent(AddEventEvent event, Emitter<EventState> emit) async {
    try {
      await addEvent(event.event);
      add(LoadDateEvents(event.event.date));
    } catch (e) {
      emit(EventError(e.toString()));
    }
  }

  Future<void> _onUpdateEventEvent(UpdateEventEvent event, Emitter<EventState> emit) async {
    try {
      await updateEvent(event.event);
      add(LoadDateEvents(event.event.date));
    } catch (e) {
      emit(EventError(e.toString()));
    }
  }

  Future<void> _onDeleteEventEvent(DeleteEventEvent event, Emitter<EventState> emit) async {
    try {
      await deleteEvent(event.id);
      add(LoadDateEvents(event.currentDate));
    } catch (e) {
      emit(EventError(e.toString()));
    }
  }
}
