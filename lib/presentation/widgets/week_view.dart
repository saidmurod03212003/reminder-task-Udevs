import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:calendar/core/utils/calendar_utils.dart';
import 'package:calendar/presentation/bloc/calendar_cubit.dart';
import 'package:calendar/presentation/bloc/event_bloc.dart';
import 'package:calendar/presentation/bloc/event_state.dart';
import 'package:calendar/presentation/bloc/event_event.dart';

class WeekView extends StatefulWidget {
  const WeekView({super.key});

  @override
  State<WeekView> createState() => _WeekViewState();
}

class _WeekViewState extends State<WeekView> {
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: CalendarUtils.initialWeekPage);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildDaysOfWeek(),
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            itemCount: ((CalendarUtils.maxYear - CalendarUtils.minYear + 1) * 365) ~/ 7,
            onPageChanged: (page) {
              final newWeekStart = CalendarUtils.getWeekFromPage(page);
              context.read<CalendarCubit>().selectDate(newWeekStart);

              context.read<EventBloc>().add(LoadMonthEvents(newWeekStart.year, newWeekStart.month));
            },
            itemBuilder: (context, index) {
              final weekStart = CalendarUtils.getWeekFromPage(index);
              final List<DateTime> weekDays = List.generate(7, (i) => weekStart.add(Duration(days: i)));
              return _buildWeekRow(weekDays);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDaysOfWeek() {
    final days = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: days
            .map((day) => Text(
                  day,
                  style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
                ))
            .toList(),
      ),
    );
  }

  Widget _buildWeekRow(List<DateTime> days) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: days.map((day) => _buildDayCell(day)).toList(),
    );
  }

  Widget _buildDayCell(DateTime day) {
    return BlocBuilder<EventBloc, EventState>(
      builder: (context, state) {
        bool hasEvents = false;
        if (state is EventLoaded) {
          hasEvents = state.events.any((e) => e.date.year == day.year && e.date.month == day.month && e.date.day == day.day);
        }

        final isSelected = context.select((CalendarCubit cubit) => 
            cubit.state.selectedDate.year == day.year &&
            cubit.state.selectedDate.month == day.month &&
            cubit.state.selectedDate.day == day.day);

        return GestureDetector(
          onTap: () {
            context.read<CalendarCubit>().selectDate(day);
            context.read<EventBloc>().add(LoadDateEvents(day));
          },
          child: Container(
            margin: const EdgeInsets.all(4),
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isSelected ? Colors.blue : Colors.transparent,
              shape: BoxShape.circle,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${day.day}',
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.black,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                if (hasEvents)
                  Container(
                    margin: const EdgeInsets.only(top: 2),
                    width: 4,
                    height: 4,
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
