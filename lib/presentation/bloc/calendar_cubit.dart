import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum CalendarViewType { year, month, week, day }

class CalendarState extends Equatable {
  final DateTime selectedDate;
  final CalendarViewType viewType;

  const CalendarState({
    required this.selectedDate,
    required this.viewType,
  });

  CalendarState copyWith({
    DateTime? selectedDate,
    CalendarViewType? viewType,
  }) {
    return CalendarState(
      selectedDate: selectedDate ?? this.selectedDate,
      viewType: viewType ?? this.viewType,
    );
  }

  @override
  List<Object> get props => [selectedDate, viewType];
}

class CalendarCubit extends Cubit<CalendarState> {
  CalendarCubit()
      : super(CalendarState(
          selectedDate: DateTime.now(),
          viewType: CalendarViewType.month,
        ));

  void selectDate(DateTime date) {
    emit(state.copyWith(selectedDate: date));
  }

  void changeViewType(CalendarViewType viewType) {
    emit(state.copyWith(viewType: viewType));
  }
}
