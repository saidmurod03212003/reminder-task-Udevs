import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:calendar/core/utils/calendar_utils.dart';
import 'package:calendar/presentation/bloc/calendar_cubit.dart';
import 'package:calendar/domain/entities/event.dart';
import 'package:calendar/presentation/bloc/event_bloc.dart';
import 'package:calendar/presentation/bloc/event_event.dart';
import 'package:calendar/presentation/bloc/event_state.dart';

class MonthView extends StatefulWidget {
  const MonthView({super.key});

  @override
  State<MonthView> createState() => _MonthViewState();
}

class _MonthViewState extends State<MonthView> {
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: CalendarUtils.initialMonthPage);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CalendarCubit, CalendarState>(
      builder: (context, state) {
        final daysInMonth = CalendarUtils.getDaysInMonth(state.selectedDate);
        final rowCount = daysInMonth.length ~/ 7;
        final screenWidth = MediaQuery.of(context).size.width;
        final pageHeight = (screenWidth / 7) * rowCount;

        return Column(
          children: [
            _buildDaysOfWeek(),
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              height: pageHeight,
              child: BlocListener<CalendarCubit, CalendarState>(
                listenWhen: (previous, current) => 
                    previous.selectedDate.year != current.selectedDate.year ||
                    previous.selectedDate.month != current.selectedDate.month,
            listener: (context, state) {
              final targetPage = (state.selectedDate.year - CalendarUtils.minYear) * 12 + state.selectedDate.month - 1;
              if (_pageController.hasClients && _pageController.page?.round() != targetPage) {
                _pageController.animateToPage(targetPage, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
              }
            },
            child: PageView.builder(
              controller: _pageController,
              itemCount: (CalendarUtils.maxYear - CalendarUtils.minYear + 1) * 12,
              onPageChanged: (page) {
                final newDate = CalendarUtils.getMonthFromPage(page);
                final currentState = context.read<CalendarCubit>().state.selectedDate;
                if (currentState.year != newDate.year || currentState.month != newDate.month) {
                  context.read<CalendarCubit>().selectDate(newDate);
                  context.read<EventBloc>().add(LoadMonthEvents(newDate.year, newDate.month));
                }
              },
              itemBuilder: (context, index) {
                final monthDate = CalendarUtils.getMonthFromPage(index);
                final days = CalendarUtils.getDaysInMonth(monthDate);
                return _buildMonthGrid(days, monthDate);
              },
            ),
          ),
        ),
      ],
    );
      },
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

  Widget _buildMonthGrid(List<DateTime> days, DateTime currentMonth) {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        childAspectRatio: 1.0,
      ),
      itemCount: days.length,
      itemBuilder: (context, index) {
        final day = days[index];
        final isCurrentMonth = day.month == currentMonth.month;
        return _buildDayCell(day, isCurrentMonth);
      },
    );
  }

  Widget _buildDayCell(DateTime day, bool isCurrentMonth) {
    return BlocBuilder<EventBloc, EventState>(
      builder: (context, state) {
        List<EventEntity> dayEvents = [];
        if (state is EventLoaded) {
          dayEvents = state.events.where((e) => e.date.year == day.year && e.date.month == day.month && e.date.day == day.day).toList();
        }

        final isSelected = context.select((CalendarCubit cubit) => 
            cubit.state.selectedDate.year == day.year &&
            cubit.state.selectedDate.month == day.month &&
            cubit.state.selectedDate.day == day.day);

        return GestureDetector(
          onTap: () {
            context.read<CalendarCubit>().selectDate(day);
          },
          child: Container(
            margin: const EdgeInsets.all(4),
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
                    color: isSelected
                        ? Colors.white
                        : (isCurrentMonth ? Colors.black : Colors.grey),
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                if (dayEvents.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: dayEvents.take(3).map((e) => Container(
                        margin: const EdgeInsets.symmetric(horizontal: 1),
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Color(e.colorCode),
                          shape: BoxShape.circle,
                        ),
                      )).toList(),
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
