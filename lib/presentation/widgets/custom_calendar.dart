import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:calendar/presentation/bloc/calendar_cubit.dart';
import 'package:calendar/presentation/widgets/month_view.dart';
import 'package:calendar/presentation/widgets/week_view.dart';
import 'package:calendar/presentation/widgets/day_view.dart';
import 'package:calendar/presentation/widgets/year_view.dart';

class CustomCalendar extends StatelessWidget {
  const CustomCalendar({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CalendarCubit, CalendarState>(
      builder: (context, state) {
        switch (state.viewType) {
          case CalendarViewType.month:
            return const MonthView();
          case CalendarViewType.week:
            return const WeekView();
          case CalendarViewType.day:
            return const DayView();
          case CalendarViewType.year:
            return const YearView();
        }
      },
    );
  }
}
